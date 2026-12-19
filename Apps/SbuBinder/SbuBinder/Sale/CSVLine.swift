/// One line of comma-separated text; fields with a comma, a quote or a line break are quoted.
nonisolated enum CSVLine {
    static func of(_ fields: [String]) -> String {
        fields.map { field in
            field.contains { ",\"\n\r".contains($0) } ? "\"" + field.replacing("\"", with: "\"\"") + "\"" : field
        }.joined(separator: ",")
    }
}
