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
                    .foregroundStyle(nowPlaying.state.isPlaying ? Brutal.accent : Brutal.dim)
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
        .foregroundStyle(Brutal.ink)
        .brutalBox()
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
                .font(Brutal.mono(15, .bold))
                .lineLimit(2)
            Text(nowPlaying.artist ?? fallback)
                .font(Brutal.mono(12))
                .foregroundStyle(Brutal.ink.opacity(0.8))
                .lineLimit(1)
            if let album = nowPlaying.album {
                Text(album)
                    .font(Brutal.mono(10))
                    .foregroundStyle(Brutal.dim)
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
                    .background(Brutal.background)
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
        .clipped()
        .overlay(Rectangle().strokeBorder(isPlaying ? Brutal.accent : Brutal.line, lineWidth: Brutal.border))
        .animation(.easeOut(duration: 0.15), value: isHovering)
        .onHover { isHovering = $0 }
        .onTapGesture {
            if let openURL { NSWorkspace.shared.open(openURL) }
        }
        .help(openURL == nil ? "" : "Open in Spotify")
    }
}
