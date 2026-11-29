import SwiftUI

struct SonosPage: View {
    @State private var showSound = false

    var body: some View {
        if showSound {
            SoundSettingsView(onBack: { showSound = false })
        } else {
            SonosMainPage(onOpenSound: { showSound = true })
        }
    }
}

private struct SonosMainPage: View {
    @Environment(SpeakerStore.self) private var store
    let onOpenSound: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            if let group = store.heroGroup {
                ScrollView {
                    VStack(spacing: 14) {
                        HeroPlayerView(group: group)
                            .id(group.id)
                        RoomsSection()
                    }
                    .padding(12)
                }
                .scrollIndicators(.never)
                .frame(maxHeight: 620)
                .fixedSize(horizontal: false, vertical: true)
            } else {
                SonosEmptyState()
                    .padding(.vertical, 36)
                    .frame(maxWidth: .infinity)
            }
            Rectangle().fill(Theme.line).frame(height: 1)
            SonosBottomBar(onOpenSound: onOpenSound)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
    }
}

private struct SonosEmptyState: View {
    @Environment(SpeakerStore.self) private var store

    private static let localNetworkSettings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocalNetwork")

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: store.isDiscovering ? "dot.radiowaves.left.and.right" : "hifispeaker.2")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(Theme.tertiary)
            Text(store.isDiscovering ? "Looking for speakers…" : "No speakers found")
                .font(Theme.text(15, .semibold))
            Text(store.isDiscovering ? "Listening for Sonos on this network." : store.issue?.message ?? "Listening for Sonos on this network.")
                .font(Theme.text(12))
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            if !store.isDiscovering {
                HStack(spacing: 8) {
                    if store.issue == .localNetworkBlocked, let url = Self.localNetworkSettings {
                        Button("Open Settings") { NSWorkspace.shared.open(url) }
                            .buttonStyle(HumButtonStyle(kind: .primary))
                    }
                    Button("Try Again") { Task { await store.rediscover() } }
                        .buttonStyle(HumButtonStyle())
                }
            }
        }
    }
}

private struct SonosBottomBar: View {
    @Environment(SpeakerStore.self) private var store
    let onOpenSound: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            SleepTimerMenu()
            Button("Sound", action: onOpenSound)
                .buttonStyle(HumButtonStyle())
                .disabled(store.allMembers.isEmpty)
                .help("Bass, treble and loudness")
            Spacer()
            if store.isDiscovering {
                ProgressView()
                    .controlSize(.small)
            }
            Button("Rescan") { Task { await store.rediscover() } }
                .buttonStyle(HumButtonStyle())
                .help("Search for speakers again")
        }
    }
}
