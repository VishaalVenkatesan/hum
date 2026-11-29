import CoreAudio
import Observation

struct AudioDevice: Identifiable, Hashable {
    let id: AudioDeviceID
    let name: String
}

@MainActor
@Observable
final class AudioDevices {
    enum Direction {
        case output
        case input

        fileprivate var scope: AudioObjectPropertyScope {
            self == .output ? kAudioObjectPropertyScopeOutput : kAudioObjectPropertyScopeInput
        }

        fileprivate var defaultSelector: AudioObjectPropertySelector {
            self == .output ? kAudioHardwarePropertyDefaultOutputDevice : kAudioHardwarePropertyDefaultInputDevice
        }
    }

    private(set) var outputs: [AudioDevice] = []
    private(set) var inputs: [AudioDevice] = []
    private(set) var currentOutput: AudioDeviceID?
    private(set) var currentInput: AudioDeviceID?

    var currentOutputName: String? { outputs.first { $0.id == currentOutput }?.name }

    func refresh() {
        let ids = Self.allDeviceIDs()
        outputs = Self.devices(in: ids, direction: .output)
        inputs = Self.devices(in: ids, direction: .input)
        currentOutput = Self.defaultDevice(.output)
        currentInput = Self.defaultDevice(.input)
    }

    func select(_ device: AudioDevice, for direction: Direction) {
        var id = device.id
        let size = UInt32(MemoryLayout<AudioDeviceID>.size)
        var address = Self.address(direction.defaultSelector)
        AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, size, &id)
        if direction == .output {
            var systemAddress = Self.address(kAudioHardwarePropertyDefaultSystemOutputDevice)
            AudioObjectSetPropertyData(AudioObjectID(kAudioObjectSystemObject), &systemAddress, 0, nil, size, &id)
        }
        refresh()
    }

    private static func address(_ selector: AudioObjectPropertySelector, scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private static func allDeviceIDs() -> [AudioDeviceID] {
        var address = address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        let system = AudioObjectID(kAudioObjectSystemObject)
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr else { return [] }
        var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &ids) == noErr else { return [] }
        return ids
    }

    private static func devices(in ids: [AudioDeviceID], direction: Direction) -> [AudioDevice] {
        ids.filter { hasStreams($0, scope: direction.scope) }
            .compactMap { id in name(of: id).map { AudioDevice(id: id, name: $0) } }
            .filter { !$0.name.hasPrefix("CADefaultDevice") }
    }

    private static func hasStreams(_ id: AudioDeviceID, scope: AudioObjectPropertyScope) -> Bool {
        var address = address(kAudioDevicePropertyStreams, scope: scope)
        var size: UInt32 = 0
        return AudioObjectGetPropertyDataSize(id, &address, 0, nil, &size) == noErr && size > 0
    }

    private static func name(of id: AudioDeviceID) -> String? {
        var address = address(kAudioObjectPropertyName)
        var size = UInt32(MemoryLayout<CFString?>.size)
        var name: CFString?
        let status = withUnsafeMutablePointer(to: &name) { AudioObjectGetPropertyData(id, &address, 0, nil, &size, $0) }
        guard status == noErr, let name else { return nil }
        return name as String
    }

    private static func defaultDevice(_ direction: Direction) -> AudioDeviceID? {
        var address = address(direction.defaultSelector)
        var id = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &id) == noErr, id != 0 else { return nil }
        return id
    }
}
