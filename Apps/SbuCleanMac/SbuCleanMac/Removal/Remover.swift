import Foundation

/// Removes what is marked: files to the Trash, library items through Photos. Nothing is erased for good.
///
/// Before touching a group it checks that a photo to keep is still there, unchanged; a marked
/// file that changed or vanished since the scan is skipped and listed.
nonisolated struct Remover: Sendable {
    let files: any FileTrashing
    let library: any PhotoLibraryReading

    func remove(_ marked: Set<String>, groups: [MatchGroup], items: [String: PhotoItem]) async -> RemovalReport {
        var report = RemovalReport()
        var libraryItems: [PhotoItem] = []
        let libraryIDs = groups.flatMap(\.members).compactMap { items[$0]?.libraryIdentifier }
        let inLibrary = libraryIDs.isEmpty ? [] : await library.existing(libraryIDs)

        for group in groups {
            let members = group.members.compactMap { items[$0] }
            let toRemove = members.filter { marked.contains($0.id) }
            guard !toRemove.isEmpty else { continue }

            let hasKeeper = members.contains { !marked.contains($0.id) && isUnchanged($0, inLibrary: inLibrary) }
            guard hasKeeper else {
                report.skipped += toRemove.map { SkippedItem(item: $0, reason: .keeperGone) }
                continue
            }
            for item in toRemove {
                switch item.location {
                case .file(let url):
                    if let reason = trash(item, at: url) {
                        report.skipped.append(SkippedItem(item: item, reason: reason))
                    } else {
                        report.removed.append(item)
                    }
                case .library(let identifier):
                    if inLibrary.contains(identifier) {
                        libraryItems.append(item)
                    } else {
                        report.skipped.append(SkippedItem(item: item, reason: .missing))
                    }
                }
            }
        }

        if !libraryItems.isEmpty {
            do {
                try await library.delete(libraryItems.compactMap(\.libraryIdentifier))
                report.removed += libraryItems
            } catch {
                report.skipped += libraryItems.map { SkippedItem(item: $0, reason: .declined) }
            }
        }
        return report
    }

    private func isUnchanged(_ item: PhotoItem, inLibrary: Set<String>) -> Bool {
        switch item.location {
        case .file(let url): files.stamp(of: url) == FileStamp(byteSize: item.byteSize, modified: item.modificationDate)
        case .library(let identifier): inLibrary.contains(identifier)
        }
    }

    /// Moves one file to the Trash; the reason when it stays.
    private func trash(_ item: PhotoItem, at url: URL) -> RemovalSkip? {
        guard let stamp = files.stamp(of: url) else { return .missing }
        guard stamp == FileStamp(byteSize: item.byteSize, modified: item.modificationDate) else { return .changed }

        do {
            try files.trash(url)
            return nil
        } catch TrashError.noTrash {
            return .noTrash
        } catch {
            return .failed
        }
    }
}
