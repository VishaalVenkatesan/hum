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
            Rectangle().fill(Brutal.line).frame(height: Brutal.border)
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
            Text(store.isDiscovering ? "SCANNING…" : "NO SPEAKERS")
                .font(Brutal.label(16))
                .tracking(2)
            Text(store.isDiscovering ? "Listening for Sonos on this network." : store.issue?.message ?? "Listening for Sonos on this network.")
                .font(Brutal.mono(11))
                .foregroundStyle(Brutal.dim)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            if !store.isDiscovering {
                HStack(spacing: 8) {
                    if store.issue == .localNetworkBlocked, let url = Self.localNetworkSettings {
                        Button("Open Settings") { NSWorkspace.shared.open(url) }
                            .buttonStyle(BrutalButtonStyle(kind: .primary))
                    }
                    Button("Try Again") { Task { await store.rediscover() } }
                        .buttonStyle(BrutalButtonStyle())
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
            Button("EQ", action: onOpenSound)
                .buttonStyle(BrutalButtonStyle())
                .disabled(store.allMembers.isEmpty)
                .help("Bass, treble and loudness")
            Spacer()
            if store.isDiscovering {
                Text("SCAN…")
                    .font(Brutal.label(10))
                    .foregroundStyle(Brutal.dim)
            }
            Button("Rescan") { Task { await store.rediscover() } }
                .buttonStyle(BrutalButtonStyle())
                .help("Search for speakers again")
        }
    }
}
