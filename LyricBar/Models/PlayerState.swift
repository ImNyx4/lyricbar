import Foundation

enum PlayerState: String {
    case playing
    case paused
    case stopped
    case notRunning

    init(from string: String) {
        switch string.lowercased() {
        case "playing": self = .playing
        case "paused": self = .paused
        case "stopped": self = .stopped
        default: self = .notRunning
        }
    }
}
