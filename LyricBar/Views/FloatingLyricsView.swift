import SwiftUI

struct FloatingLyricsView: View {
    @ObservedObject var viewModel: LyricsViewModel

    @AppStorage("lyricLineCount") private var lineCount: Int = 5
    @AppStorage("lyricFontSize") private var fontSize: Double = 16

    @State private var isHovering = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(spacing: 6) {
                // Header: artwork + track info
                if !viewModel.currentTrack.name.isEmpty {
                    HStack(spacing: 8) {
                        AsyncImage(url: URL(string: viewModel.currentTrack.artworkURL)) { image in
                            image.resizable()
                        } placeholder: {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(.white.opacity(0.1))
                        }
                        .frame(width: 32, height: 32)
                        .clipShape(RoundedRectangle(cornerRadius: 4))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.currentTrack.name)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.white.opacity(0.7))
                                .lineLimit(1)
                            Text(viewModel.currentTrack.artist)
                                .font(.system(size: 10))
                                .foregroundStyle(.white.opacity(0.4))
                                .lineLimit(1)
                        }
                    }
                    .padding(.bottom, 4)
                }

                // Lyrics content
                lyricsContent
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Hide button (top-left, visible on hover)
            if isHovering {
                Button(action: {
                    NSApp.windows
                        .first { $0 is NSPanel && $0.isVisible }?
                        .close()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.7))
                }
                .buttonStyle(.plain)
                .padding(8)
                .transition(.opacity)
            }
        }
        .ignoresSafeArea()
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
    }

    @ViewBuilder
    private var lyricsContent: some View {
        switch viewModel.playerState {
        case .notRunning:
            statusText("Open Spotify to see lyrics")
        case .stopped:
            statusText("No song playing")
        case .playing, .paused:
            if viewModel.currentTrack.isAd {
                statusText("Ad playing...")
            } else if viewModel.isFetchingLyrics {
                statusText("Loading lyrics...")
            } else if viewModel.lyrics.isEmpty {
                statusText("No lyrics available")
            } else if viewModel.lyrics.isSynced {
                syncedLyricsView
                    .opacity(viewModel.playerState == .paused ? 0.6 : 1.0)
            } else {
                plainLyricsView
                    .opacity(viewModel.playerState == .paused ? 0.6 : 1.0)
            }
        }
    }

    private var syncedLyricsView: some View {
        let lines = viewModel.lyrics.syncedLines
        let current = viewModel.currentLineIndex
        let half = lineCount / 2

        return VStack(spacing: 6) {
            ForEach((-half)...half, id: \.self) { offset in
                let index = current + offset
                if index >= 0 && index < lines.count {
                    LyricLineView(
                        text: lines[index].text,
                        distance: abs(offset),
                        baseSize: CGFloat(fontSize)
                    )
                    .id("\(index)-\(lines[index].timestamp)")
                    .transition(.opacity)
                } else {
                    Text(" ")
                        .font(.caption)
                        .foregroundStyle(.clear)
                }
            }
        }
        .animation(.easeInOut(duration: 0.3), value: current)
    }

    private var plainLyricsView: some View {
        ScrollView {
            Text(viewModel.lyrics.plainText)
                .font(.system(size: fontSize - 2))
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 4)
        }
    }

    private func statusText(_ text: String) -> some View {
        Text(text)
            .font(.title3)
            .foregroundStyle(.white.opacity(0.5))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
