import Foundation

struct LyricsData {
    let syncedLines: [LyricLine]
    let plainText: String
    let isSynced: Bool

    static let empty = LyricsData(syncedLines: [], plainText: "", isSynced: false)

    var isEmpty: Bool {
        syncedLines.isEmpty && plainText.isEmpty
    }
}
