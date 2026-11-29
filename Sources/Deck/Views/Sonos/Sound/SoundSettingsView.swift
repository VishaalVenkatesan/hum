import SwiftUI

struct SoundSettingsView: View {
    @Environment(SpeakerStore.self) private var store
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Button(action: onBack) {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                        Text("Sound")
                            .font(Theme.text(14, .semibold))
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressableStyle())
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)

            ScrollView {
                VStack(spacing: 10) {
                    PlaybackCard()
                    ForEach(store.allMembers) { member in
                        SpeakerSoundCard(member: member)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
        }
    }
}

private struct SpeakerSoundCard: View {
    @Environment(SpeakerStore.self) private var store
    let member: SonosMember

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(member.name)
                        .font(Theme.text(13, .semibold))
                    if let subtitle {
                        Text(subtitle)
                            .font(Theme.text(11))
                            .foregroundStyle(Theme.secondary)
                    }
                }
                Spacer()
                if store.sound[member.id] != nil && store.sound[member.id] != .flat {
                    Button("Reset") { store.resetSound(for: member) }
                        .buttonStyle(DeckButtonStyle())
                        .transition(.opacity)
                }
            }

            if let settings = store.sound[member.id] {
                EQRow(title: "Bass", value: settings.bass) { store.setBass($0, for: member) }
                EQRow(title: "Treble", value: settings.treble) { store.setTreble($0, for: member) }
                Toggle(isOn: Binding(get: { settings.loudness }, set: { store.setLoudness($0, for: member) })) {
                    Text("Loudness")
                        .font(Theme.text(13))
                }
                .toggleStyle(DeckToggleStyle())

                if let info = store.speakerInfo[member.id] {
                    CardDivider()
                    SwitchRow(title: "Status Light", isOn: info.statusLight) { store.setStatusLight($0, for: member) }
                    SwitchRow(title: "Lock Touch Controls", isOn: info.buttonsLocked) { store.setButtonsLocked($0, for: member) }
                }
            } else {
                ProgressView()
                    .controlSize(.small)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(12)
        .card()
        .animation(.easeOut(duration: 0.2), value: store.sound[member.id])
        .task {
            async let sound: Void = store.loadSound(for: member)
            async let info: Void = store.loadSpeakerInfo(for: member)
            _ = await (sound, info)
        }
    }

    private var subtitle: String? {
        guard let info = store.speakerInfo[member.id] else { return nil }
        let parts = [info.model, info.firmware.map { "Version \($0)" }].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}

private struct PlaybackCard: View {
    @Environment(SpeakerStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Crossfade")
                .font(Theme.text(13, .semibold))
            Text("Blend the end of one song into the next.")
                .font(Theme.text(11))
                .foregroundStyle(Theme.secondary)
            ForEach(store.groups) { group in
                SwitchRow(title: group.name, isOn: store.nowPlaying[group.id]?.crossfade ?? false) {
                    store.setCrossfade($0, for: group)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .card()
    }
}

private struct SwitchRow: View {
    let title: String
    let isOn: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        Toggle(isOn: Binding(get: { isOn }, set: onChange)) {
            Text(title)
                .font(Theme.text(13))
        }
        .toggleStyle(DeckToggleStyle())
    }
}

private struct EQRow: View {
    let title: String
    let value: Int
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .font(Theme.text(13))
                .frame(width: 48, alignment: .leading)
            CenteredBar(value: value, range: 10, onChange: onChange)
            Text(value > 0 ? "+\(value)" : "\(value)")
                .font(Theme.numeric(12))
                .foregroundStyle(Theme.secondary)
                .frame(width: 24, alignment: .trailing)
        }
    }
}

private struct CenteredBar: View {
    let value: Int
    let range: Int
    let onChange: (Int) -> Void

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let mid = width / 2
            let offset = CGFloat(value) / CGFloat(range) * mid
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.track)
                Rectangle()
                    .fill(Theme.accent)
                    .frame(width: abs(offset))
                    .offset(x: offset >= 0 ? mid : mid + offset)
                Rectangle()
                    .fill(Theme.secondary)
                    .frame(width: 1.5, height: 10)
                    .offset(x: mid - 0.75)
            }
            .frame(height: 5)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { drag in
                    let ratio = (drag.location.x - mid) / mid
                    let next = Int((ratio * CGFloat(range)).rounded())
                    let clamped = min(max(next, -range), range)
                    if clamped != value { onChange(clamped) }
                }
            )
            .animation(.easeOut(duration: 0.1), value: value)
        }
        .frame(height: 18)
    }
}
