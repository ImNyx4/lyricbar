import Foundation

class LyricsService {
    private var cache: [String: LyricsData] = [:]
    private let cacheLimit = 50
    private var cacheOrder: [String] = []
    private var currentTask: Task<Void, Never>?

    func fetchLyrics(for track: SpotifyTrack) async -> LyricsData {
        let cacheKey = "\(track.name)|\(track.artist)"

        if let cached = cache[cacheKey] {
            return cached
        }

        // Try exact match first
        if let data = await fetchFromLRCLIB(
            trackName: track.name,
            artistName: track.artist,
            albumName: track.album,
            duration: track.duration
        ) {
            store(data, for: cacheKey)
            return data
        }

        // Fallback: search endpoint
        if let data = await searchLRCLIB(
            trackName: track.name,
            artistName: track.artist,
            duration: track.duration
        ) {
            store(data, for: cacheKey)
            return data
        }

        let empty = LyricsData.empty
        store(empty, for: cacheKey)
        return empty
    }

    func cancelCurrentFetch() {
        currentTask?.cancel()
        currentTask = nil
    }

    // MARK: - LRCLIB API

    private func fetchFromLRCLIB(
        trackName: String,
        artistName: String,
        albumName: String,
        duration: TimeInterval
    ) async -> LyricsData? {
        var components = URLComponents(string: "https://lrclib.net/api/get")!
        components.queryItems = [
            URLQueryItem(name: "track_name", value: trackName),
            URLQueryItem(name: "artist_name", value: artistName),
            URLQueryItem(name: "album_name", value: albumName),
            URLQueryItem(name: "duration", value: String(Int(duration)))
        ]

        guard let url = components.url else { return nil }
        return await fetchAndParse(url: url)
    }

    private func searchLRCLIB(
        trackName: String,
        artistName: String,
        duration: TimeInterval
    ) async -> LyricsData? {
        var components = URLComponents(string: "https://lrclib.net/api/search")!
        components.queryItems = [
            URLQueryItem(name: "track_name", value: trackName),
            URLQueryItem(name: "artist_name", value: artistName)
        ]

        guard let url = components.url else { return nil }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else { return nil }

            let results = try JSONDecoder().decode([LRCLIBResult].self, from: data)

            // Find best match by duration
            let target = Int(duration)
            let best = results.min { a, b in
                abs((a.duration ?? 0) - target) < abs((b.duration ?? 0) - target)
            }

            guard let best else { return nil }
            return parseLRCLIBResult(best)
        } catch {
            return nil
        }
    }

    private func fetchAndParse(url: URL) async -> LyricsData? {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else { return nil }

            let result = try JSONDecoder().decode(LRCLIBResult.self, from: data)
            return parseLRCLIBResult(result)
        } catch {
            return nil
        }
    }

    private func parseLRCLIBResult(_ result: LRCLIBResult) -> LyricsData {
        if let synced = result.syncedLyrics, !synced.isEmpty {
            let lines = LRCParser.parse(synced)
            if !lines.isEmpty {
                return LyricsData(syncedLines: lines, plainText: result.plainLyrics ?? "", isSynced: true)
            }
        }

        if let plain = result.plainLyrics, !plain.isEmpty {
            return LyricsData(syncedLines: [], plainText: plain, isSynced: false)
        }

        return .empty
    }

    // MARK: - Cache

    private func store(_ data: LyricsData, for key: String) {
        cache[key] = data
        cacheOrder.append(key)
        if cacheOrder.count > cacheLimit {
            let evict = cacheOrder.removeFirst()
            cache.removeValue(forKey: evict)
        }
    }
}

// MARK: - LRCLIB Response Model

private struct LRCLIBResult: Decodable {
    let syncedLyrics: String?
    let plainLyrics: String?
    let duration: Int?
}
