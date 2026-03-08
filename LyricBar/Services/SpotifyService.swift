import Foundation
import Combine

class SpotifyService: ObservableObject {
    @Published var currentTrack: SpotifyTrack = .empty
    @Published var playerPosition: TimeInterval = 0
    @Published var playerState: PlayerState = .notRunning

    private var timer: Timer?
    private var script: NSAppleScript?

    private let scriptSource = """
    if application "Spotify" is running then
        tell application "Spotify"
            set s to player state
            if s is playing or s is paused then
                set trackName to name of current track
                set trackArtist to artist of current track
                set trackAlbum to album of current track
                set trackPos to player position
                set trackID to id of current track
                set trackDuration to duration of current track
                set trackArt to artwork url of current track
                if s is playing then
                    set trackState to "playing"
                else
                    set trackState to "paused"
                end if
                return trackName & "|" & trackArtist & "|" & trackAlbum & "|" & (trackPos as string) & "|" & trackState & "|" & trackID & "|" & (trackDuration as string) & "|" & trackArt
            else
                return "|||0|stopped||0|"
            end if
        end tell
    else
        return "|||0|notRunning||0|"
    end if
    """

    init() {
        compileScript()
    }

    deinit {
        stop()
    }

    private func compileScript() {
        script = NSAppleScript(source: scriptSource)
        var error: NSDictionary?
        script?.compileAndReturnError(&error)
        if let error {
            print("AppleScript compile error: \(error)")
        }
    }

    func start() {
        poll()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.poll()
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func poll() {
        guard let script else { return }

        var error: NSDictionary?
        let result = script.executeAndReturnError(&error)

        if let error {
            print("AppleScript error: \(error)")
            DispatchQueue.main.async {
                self.playerState = .notRunning
                self.currentTrack = .empty
                self.playerPosition = 0
            }
            return
        }

        guard let output = result.stringValue else { return }
        let parts = output.components(separatedBy: "|")
        guard parts.count >= 8 else { return }

        let name = parts[0]
        let artist = parts[1]
        let album = parts[2]
        // AppleScript returns locale-dependent decimals (comma in EU locales)
        let position = TimeInterval(parts[3].replacingOccurrences(of: ",", with: ".")) ?? 0
        let state = PlayerState(from: parts[4])
        let id = parts[5]
        // Spotify duration is in milliseconds
        let durationMs = Double(parts[6].replacingOccurrences(of: ",", with: ".")) ?? 0
        let duration = durationMs / 1000.0
        let artworkURL = parts[7]

        let track = SpotifyTrack(id: id, name: name, artist: artist, album: album, duration: duration, artworkURL: artworkURL)

        DispatchQueue.main.async {
            self.playerState = state
            self.playerPosition = position
            if self.currentTrack != track {
                self.currentTrack = track
            }
        }
    }
}
