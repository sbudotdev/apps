import Foundation

/// Trees made in memory, for tests, previews and screenshots.
nonisolated enum FakeTree {
    /// Builds a tree from nested literals, giving ids in reading order and summing sizes upward.
    final class Builder {
        private var nextID: UInt32 = 0

        func file(_ name: String, _ size: Int64, kind: DiskNode.Kind = .file) -> DiskNode {
            defer { nextID += 1 }
            return DiskNode(id: nextID, name: name, size: size, kind: kind, isHidden: name.hasPrefix("."))
        }

        func folder(_ name: String, kind: DiskNode.Kind = .folder, _ children: (Builder) -> [DiskNode]) -> DiskNode {
            let id = nextID
            nextID += 1
            let children = children(self).sorted { $0.size > $1.size }
            return DiskNode(id: id, name: name, size: children.reduce(0) { $0 + $1.size }, kind: kind, isHidden: name.hasPrefix("."), children: children)
        }
    }

    /// `folders` folders of `files` files each: a million items is `wide(folders: 1000, files: 999)`.
    static func wide(folders: Int, files: Int) -> DiskNode {
        Builder().folder("Volume") { builder in
            (0..<folders).map { folder in
                builder.folder("cartella \(folder)") { builder in
                    (0..<files).map { builder.file("file \($0)", Int64(4096 * (1 + ($0 + folder) % 7))) }
                }
            }
        }
    }

    /// A home folder that looks real, for previews and screenshots.
    static func home() -> DiskNode {
        let giga: Int64 = 1_000_000_000
        let mega: Int64 = 1_000_000
        return Builder().folder("Macintosh HD") { b in
            [
                b.folder("Users") { b in
                    [b.folder("giulia") { b in
                        [
                            b.folder("Movies") { b in
                                [
                                    b.file("Matrimonio Sara 4K.mov", 38 * giga),
                                    b.file("Vacanze Sicilia.mov", 21 * giga),
                                    b.folder("Montaggi") { b in
                                        [b.file("Compleanno nonna.fcpbundle", 9 * giga, kind: .package), b.file("Saggio.mp4", 4 * giga), b.file("Prove.mp4", 900 * mega)]
                                    },
                                ]
                            },
                            b.folder("Pictures") { b in
                                [b.file("Libreria Foto.photoslibrary", 46 * giga, kind: .package), b.file("Scansioni.zip", 3 * giga)]
                            },
                            b.folder("Library") { b in
                                [
                                    b.folder("Developer") { b in [b.file("Simulatori", 17 * giga), b.file("DerivedData", 11 * giga)] },
                                    b.folder("Caches") { b in [b.file("Browser", 4 * giga), b.file("Musica", 2 * giga), b.file("Altro", 700 * mega)] },
                                    b.folder("Mail", kind: .unreadable) { _ in [] },
                                ]
                            },
                            b.folder("Downloads") { b in
                                [b.file("Installer.dmg", 8 * giga), b.file("Corso di fotografia.zip", 5 * giga), b.file("Fatture 2025.pdf", 40 * mega), b.file("Biglietti.pdf", 2 * mega)]
                            },
                            b.folder("Documents") { b in
                                [b.file("Tesi.pages", 300 * mega), b.file("Bilancio.numbers", 12 * mega), b.file(".bozze", 5 * mega)]
                            },
                        ]
                    }]
                },
                b.folder("Applications") { b in
                    [b.file("Xcode.app", 14 * giga, kind: .package), b.file("Giochi.app", 9 * giga, kind: .package), b.file("Scrittura.app", 2 * giga, kind: .package)]
                },
                b.folder("System") { b in [b.file("Library", 12 * giga)] },
                b.folder("Library") { b in [b.file("Application Support", 3 * giga), b.file("Fonts", 400 * mega)] },
            ]
        }
    }
}
