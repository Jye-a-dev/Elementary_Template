/// Joins and deduplicates Tailwind CSS class tokens while preserving order.
func cn(_ classes: String?...) -> String {
    var seen = Set<String>()
    var ordered: [String] = []

    for entry in classes {
        guard let entry else { continue }
        for token in entry.split(whereSeparator: \.isWhitespace) {
            let value = String(token)
            if seen.insert(value).inserted {
                ordered.append(value)
            }
        }
    }

    return ordered.joined(separator: " ")
}
