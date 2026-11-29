import SwiftUI

struct HeroPlayerView: View {
    @Environment(SpeakerStore.self) private var store
    @Environment(ArtworkLoader.self) private var artwork
    @Environment(LyricsService.self) private var lyrics
    @AppStorage(Preferences.showLyrics) private var showLyrics = false
    let group: SonosGroup

    private var nowPlaying: NowPlaying { store.nowPlaying[group.id] ?? .empty }
    private var art: Artwork? { artwork.artwork(for: nowPlaying.artURL) }
    private var lyricsTaskID: String { "\(showLyrics)|\(nowPlaying.title ?? "")|\(nowPlaying.artist ?? "")" }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                RoomPickerMenu(group: group)
                Spacer()
                SourceBadge(source: nowPlaying.source)
                EqualizerBars(isAnimating: nowPlaying.state.isPlaying, barCount: 4)
                    .foregroundStyle(nowPlaying.state.isPlaying ? Theme.accent : Theme.tertiary)
            }

            HStack(spacing: 14) {
                ArtTile(image: art?.image, isPlaying: nowPlaying.state.isPlaying, openURL: nowPlaying.source.appURL)
                TrackInfo(nowPlaying: nowPlaying, fallback: group.name)
            }

            if nowPlaying.hasProgress {
                HeroScrubber(group: group, nowPlaying: nowPlaying)
            }

            TransportRow(group: group, nowPlaying: nowPlaying)
            UtilityRow(group: group, nowPlaying: nowPlaying, showLyrics: $showLyrics)

            if showLyrics {
                LyricsView(nowPlaying: nowPlaying)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(14)
        .foregroundStyle(Theme.ink)
        .card()
        .animation(.easeOut(duration: 0.2), value: showLyrics)
        .task(id: nowPlaying.artURL) { await artwork.load(nowPlaying.artURL) }
        .task(id: lyricsTaskID) {
            guard showLyrics else { return }
            await lyrics.load(for: nowPlaying)
        }
    }
}

private struct TrackInfo: View {
    let nowPlaying: NowPlaying
    let fallback: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(nowPlaying.title ?? "Nothing playing")
                .font(Theme.text(15, .semibold))
                .lineLimit(2)
            Text(nowPlaying.artist ?? fallback)
                .font(Theme.text(13))
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
            if let album = nowPlaying.album {
                Text(album)
                    .font(Theme.text(12))
                    .foregroundStyle(Theme.tertiary)
                    .lineLimit(1)
            }
        }
        .contentTransition(.opacity)
        .animation(.easeInOut(duration: 0.3), value: nowPlaying.title)
    }
}

private struct ArtTile: View {
    let image: NSImage?
    let isPlaying: Bool
    let openURL: URL?

    @State private var isHovering = false

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .transition(.opacity)
            } else {
                Image(systemName: "music.note")
                    .font(.system(size: 26, weight: .medium))
                    .opacity(0.6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Theme.control)
            }
        }
        .frame(width: 76, height: 76)
        .overlay {
            if openURL != nil && isHovering {
                ZStack {
                    Color.black.opacity(0.45)
                    Image(systemName: "arrow.up.forward.app.fill")
                        .font(.system(size: 22))
                }
                .transition(.opacity)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Theme.line, lineWidth: 1))
        .shadow(color: .black.opacity(isPlaying ? 0.35 : 0), radius: 8, y: 3)
        .animation(.easeOut(duration: 0.15), value: isHovering)
        .onHover { isHovering = $0 }
        .onTapGesture {
            if let openURL { NSWorkspace.shared.open(openURL) }
        }
        .help(openURL == nil ? "" : "Open in Spotify")
    }
}
