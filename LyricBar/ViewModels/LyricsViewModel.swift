import Foundation
import Combine

@MainActor
class LyricsViewModel: ObservableObject {
    @Published var currentTrack: SpotifyTrack = .empty
    @Published var playerState: PlayerState = .notRunning
    @Published var lyrics: LyricsData = .empty
    @Published var currentLineIndex: Int = 0
    @Published var playerPosition: TimeInterval = 0
    @Published var isFetchingLyrics: Bool = false

    let spotifyService = SpotifyService()
    private let lyricsService = LyricsService()
    private var cancellables = Set<AnyCancellable>()
    private var fetchTask: Task<Void, Never>?

    init() {
        setupBindings()
    }

    func start() {
        spotifyService.start()
    }

    func stop() {
        spotifyService.stop()
        fetchTask?.cancel()
    }

    private func setupBindings() {
        // Forward player state
        spotifyService.$playerState
            .receive(on: DispatchQueue.main)
            .assign(to: &$playerState)

        // Forward position
        spotifyService.$playerPosition
            .receive(on: DispatchQueue.main)
            .sink { [weak self] position in
                guard let self else { return }
                self.playerPosition = position
                self.updateCurrentLineIndex(position: position)
            }
            .store(in: &cancellables)

        // On track change, fetch lyrics
        spotifyService.$currentTrack
            .receive(on: DispatchQueue.main)
            .removeDuplicates()
            .sink { [weak self] track in
                guard let self else { return }
                self.currentTrack = track
                self.currentLineIndex = 0
                self.lyrics = .empty

                guard !track.id.isEmpty else { return }
                self.fetchLyrics(for: track)
            }
            .store(in: &cancellables)
    }

    private func fetchLyrics(for track: SpotifyTrack) {
        fetchTask?.cancel()
        isFetchingLyrics = true

        fetchTask = Task { [weak self] in
            guard let self else { return }
            let data = await self.lyricsService.fetchLyrics(for: track)
            guard !Task.isCancelled else { return }
            self.lyrics = data
            self.isFetchingLyrics = false
        }
    }

    /// Binary search to find the current lyric line for the given position
    private func updateCurrentLineIndex(position: TimeInterval) {
        let lines = lyrics.syncedLines
        guard !lines.isEmpty else { return }

        var lo = 0
        var hi = lines.count - 1
        var result = 0

        while lo <= hi {
            let mid = (lo + hi) / 2
            if lines[mid].timestamp <= position {
                result = mid
                lo = mid + 1
            } else {
                hi = mid - 1
            }
        }

        if result != currentLineIndex {
            currentLineIndex = result
        }
    }
}
