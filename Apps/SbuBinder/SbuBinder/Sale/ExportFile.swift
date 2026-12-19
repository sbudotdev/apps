/// One file of an export, before it is written.
nonisolated struct ExportFile: Sendable, Hashable, Identifiable {
    var id: String { name }
    let name: String
    let text: String
    let copies: Int
}
