import CoreAudio
import SwiftUI

struct AudioSection: View {
    @Environment(AudioDevices.self) private var audio

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            DeviceList(title: "Output", devices: audio.outputs, current: audio.currentOutput) { audio.select($0, for: .output) }
            DeviceList(title: "Input", devices: audio.inputs, current: audio.currentInput) { audio.select($0, for: .input) }
        }
        .onAppear(perform: audio.refresh)
    }
}

private struct DeviceList: View {
    let title: String
    let devices: [AudioDevice]
    let current: AudioDeviceID?
    let onSelect: (AudioDevice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: title)
            VStack(spacing: 0) {
                if devices.isEmpty {
                    EmptyRowText(text: "No devices.")
                } else {
                    ForEach(devices) { device in
                        DeviceRow(name: device.name, isCurrent: device.id == current) { onSelect(device) }
                        if device.id != devices.last?.id {
                            CardDivider()
                        }
                    }
                }
            }
            .card()
        }
    }
}

private struct DeviceRow: View {
    let name: String
    let isCurrent: Bool
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack {
                Text(name)
                    .font(Theme.text(13, isCurrent ? .medium : .regular))
                    .foregroundStyle(isCurrent ? Theme.ink : Theme.secondary)
                    .lineLimit(1)
                Spacer()
                if isCurrent {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isHovering ? Theme.hover : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}
