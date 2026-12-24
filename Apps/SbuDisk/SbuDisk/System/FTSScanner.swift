import Foundation

/// The real scan: one `fts` walk with `lstat` sizes. Symbolic links are not followed, other volumes
/// are not entered, a file with several hard links is counted the first time only.
nonisolated struct FTSScanner: FileScanning {
    /// A file's identity across hard links.
    private struct FileID: Hashable {
        let device: dev_t
        let inode: ino_t
    }

    /// A folder being read: its children arrive before it closes.
    private struct OpenFolder {
        var node: DiskNode
        /// A folder on another volume, or the data volume seen from `/System/Volumes`: left out.
        var isDropped = false
    }

    @concurrent
    func scan(_ url: URL, onProgress: @escaping @Sendable (ScanProgress) -> Void) async throws -> ScanResult {
        let path = url.path(percentEncoded: false)
        var rootStat = stat()
        guard lstat(path, &rootStat) == 0 else { throw ScanError.unreachable }

        // On the startup disk the user's files live on the data volume, reached through firmlinks
        // (/Users, /Applications): both devices are "the disk".
        var devices: Set<dev_t> = [rootStat.st_dev]
        var dataStat = stat()
        if path == "/", stat(Self.dataVolume, &dataStat) == 0 {
            devices.insert(dataStat.st_dev)
        }

        guard let cPath = strdup(path) else { throw ScanError.unreachable }
        defer { free(cPath) }
        var arguments: [UnsafeMutablePointer<CChar>?] = [cPath, nil]
        // FTS_NOCHDIR: two volumes scan at the same time, and the working directory is one per process.
        guard let stream = fts_open(&arguments, FTS_PHYSICAL | FTS_NOCHDIR, nil) else { throw ScanError.unreachable }
        defer { fts_close(stream) }

        var open: [OpenFolder] = []
        var seenLinks: Set<FileID> = []
        var nextID: UInt32 = 0
        var progress = ScanProgress()
        var unreadable = 0
        var root: DiskNode?

        func close(as kind: DiskNode.Kind? = nil) {
            guard var folder = open.popLast(), !folder.isDropped else { return }
            if let kind {
                folder.node.kind = kind
                unreadable += 1
            }
            folder.node.children.sort { $0.size > $1.size }
            folder.node.size = folder.node.children.reduce(0) { $0 + $1.size }
            if open.isEmpty {
                root = folder.node
            } else {
                open[open.count - 1].node.children.append(folder.node)
            }
        }

        while let entry = fts_read(stream) {
            if progress.items.isMultiple(of: 2048) {
                try Task.checkCancellation()
                onProgress(progress)
            }
            let info = Int32(entry.pointee.fts_info)
            switch info {
            case FTS_D:
                let status = entry.pointee.fts_statp.pointee
                var folder = OpenFolder(node: DiskNode(id: nextID, name: Self.name(of: entry), size: 0, kind: .folder))
                let entryPath = String(cString: entry.pointee.fts_path)
                if entry.pointee.fts_level > 0, !devices.contains(status.st_dev) || Self.isOutsideTheTree(entryPath) {
                    folder.isDropped = true
                    fts_set(stream, entry, FTS_SKIP)
                } else {
                    nextID += 1
                    progress.items += 1
                    folder.node.isHidden = Self.isHidden(folder.node.name, flags: status.st_flags)
                    if status.st_flags & UInt32(SF_DATALESS) != 0 {
                        // A folder kept in the cloud: listing it would download it. Left empty.
                        fts_set(stream, entry, FTS_SKIP)
                    } else if folder.node.name.contains("."), Self.isPackage(entryPath) {
                        folder.node.kind = .package
                    }
                }
                open.append(folder)
            case FTS_DP:
                close()
            case FTS_DNR:
                close(as: .unreadable)
            case FTS_F, FTS_SL, FTS_SLNONE, FTS_DEFAULT:
                guard open.last?.isDropped != true else { continue }
                let status = entry.pointee.fts_statp.pointee
                var size = Int64(status.st_blocks) * 512
                if info == FTS_F, status.st_nlink > 1,
                   !seenLinks.insert(FileID(device: status.st_dev, inode: status.st_ino)).inserted {
                    size = 0
                }
                let name = Self.name(of: entry)
                var node = DiskNode(id: nextID, name: name, size: size, kind: info == FTS_F || info == FTS_DEFAULT ? .file : .symbolicLink)
                node.isHidden = Self.isHidden(name, flags: status.st_flags)
                nextID += 1
                progress.items += 1
                progress.size += size
                if open.isEmpty {
                    root = node
                } else {
                    open[open.count - 1].node.children.append(node)
                }
            default:
                // FTS_NS, FTS_ERR, FTS_DC: nothing to measure.
                continue
            }
        }

        // An ejected volume ends the walk like a finished one: only the root tells them apart.
        guard var root, lstat(path, &rootStat) == 0 else { throw ScanError.unreachable }
        try Task.checkCancellation()
        root.name = url.lastPathComponent
        root.isHidden = false
        onProgress(progress)
        return ScanResult(root: root, itemCount: progress.items, unreadableCount: unreadable)
    }

    private static let dataVolume = "/System/Volumes/Data"

    /// Folders that show the same files a second time: the data volume's own mount point (its files
    /// are already under `/Users`, `/Applications`…) and the root's path-resolution namespaces.
    /// Entered only when they are the folder the user asked for.
    static func isOutsideTheTree(_ path: String) -> Bool {
        [dataVolume, "/.nofollow", "/.resolve", "/.vol"].contains(path)
    }

    private static func name(of entry: UnsafeMutablePointer<FTSENT>) -> String {
        // `fts_name` is a C flexible array: the name starts at the field and runs to its NUL.
        withUnsafePointer(to: &entry.pointee.fts_name) { pointer in
            String(cString: UnsafeRawPointer(pointer).assumingMemoryBound(to: CChar.self))
        }
    }

    private static func isHidden(_ name: String, flags: UInt32) -> Bool {
        name.hasPrefix(".") || flags & UInt32(UF_HIDDEN) != 0
    }

    private static func isPackage(_ path: String) -> Bool {
        (try? URL(filePath: path, directoryHint: .isDirectory).resourceValues(forKeys: [.isPackageKey]).isPackage) ?? false
    }
}
