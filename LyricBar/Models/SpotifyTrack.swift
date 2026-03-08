import Foundation

struct SpotifyTrack: Equatable {
    let id: String
    let name: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let artworkURL: String

    var isAd: Bool { id.contains(":ad:") }

    static let empty = SpotifyTrack(id: "", name: "", artist: "", album: "", duration: 0, artworkURL: "")
}
