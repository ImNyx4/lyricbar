import Foundation

enum LRCParser {
    /// Parses LRC format text into sorted LyricLine array.
    /// Format: [mm:ss.xx] text
    static func parse(_ lrc: String) -> [LyricLine] {
        var lines: [LyricLine] = []

        for rawLine in lrc.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            guard line.hasPrefix("[") else { continue }

            // Extract all timestamps from the line (supports multiple: [00:01.00][00:02.00] text)
            var searchRange = line.startIndex..<line.endIndex
            var timestamps: [TimeInterval] = []
            var lastBracketEnd = line.startIndex

            while let openRange = line.range(of: "[", range: searchRange),
                  let closeRange = line.range(of: "]", range: openRange.upperBound..<line.endIndex) {
                let tag = String(line[openRange.upperBound..<closeRange.lowerBound])
                if let ts = parseTimestamp(tag) {
                    timestamps.append(ts)
                    lastBracketEnd = closeRange.upperBound
                }
                searchRange = closeRange.upperBound..<line.endIndex
            }

            guard !timestamps.isEmpty else { continue }

            let text = String(line[lastBracketEnd...]).trimmingCharacters(in: .whitespaces)

            for ts in timestamps {
                lines.append(LyricLine(timestamp: ts, text: text))
            }
        }

        return lines.sorted { $0.timestamp < $1.timestamp }
    }

    /// Parses "mm:ss.xx" or "mm:ss" into TimeInterval
    private static func parseTimestamp(_ tag: String) -> TimeInterval? {
        let parts = tag.components(separatedBy: ":")
        guard parts.count == 2,
              let minutes = Double(parts[0]) else { return nil }

        let secParts = parts[1].components(separatedBy: ".")
        guard let seconds = Double(secParts[0]) else { return nil }

        var result = minutes * 60 + seconds

        if secParts.count > 1, let frac = Double("0." + secParts[1]) {
            result += frac
        }

        return result
    }
}
