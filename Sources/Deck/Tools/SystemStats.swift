import Darwin
import Foundation
import IOKit
import IOKit.ps
import Observation

struct BatteryInfo: Equatable {
    let percent: Int
    let isCharging: Bool
    let onAC: Bool
    let cycles: Int?
    let healthPercent: Int?
}

@MainActor
@Observable
final class SystemStats {
    private(set) var cpuPercent: Double = 0
    private(set) var memoryUsed: UInt64 = 0
    private(set) var memoryTotal: UInt64 = ProcessInfo.processInfo.physicalMemory
    private(set) var diskFree: Int64 = 0
    private(set) var diskTotal: Int64 = 0
    private(set) var battery: BatteryInfo?
    private(set) var uptime: TimeInterval = 0

    var diskUsedFraction: Double {
        guard diskTotal > 0 else { return 0 }
        return 1 - Double(diskFree) / Double(diskTotal)
    }

    @ObservationIgnored private var previousTicks: (busy: UInt64, total: UInt64)?

    func refresh() {
        cpuPercent = sampleCPU()
        memoryUsed = sampleMemory()
        (diskFree, diskTotal) = sampleDisk()
        battery = sampleBattery()
        uptime = ProcessInfo.processInfo.systemUptime
    }

    private func sampleCPU() -> Double {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return cpuPercent }
        let user = UInt64(info.cpu_ticks.0), system = UInt64(info.cpu_ticks.1), idle = UInt64(info.cpu_ticks.2), nice = UInt64(info.cpu_ticks.3)
        let busy = user + system + nice
        let total = busy + idle
        defer { previousTicks = (busy, total) }
        guard let previous = previousTicks, total > previous.total else { return cpuPercent }
        return Double(busy - previous.busy) / Double(total - previous.total) * 100
    }

    private func sampleMemory() -> UInt64 {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &stats) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return memoryUsed }
        let page = UInt64(vm_kernel_page_size)
        let used = UInt64(stats.active_count) + UInt64(stats.wire_count) + UInt64(stats.compressor_page_count)
        return used * page
    }

    private func sampleDisk() -> (Int64, Int64) {
        let keys: Set<URLResourceKey> = [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]
        guard let values = try? URL(fileURLWithPath: "/").resourceValues(forKeys: keys) else { return (diskFree, diskTotal) }
        return (values.volumeAvailableCapacityForImportantUsage ?? 0, Int64(values.volumeTotalCapacity ?? 0))
    }

    private func sampleBattery() -> BatteryInfo? {
        guard
            let blob = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
            let sources = IOPSCopyPowerSourcesList(blob)?.takeRetainedValue() as? [CFTypeRef],
            let source = sources.first,
            let description = IOPSGetPowerSourceDescription(blob, source)?.takeUnretainedValue() as? [String: Any],
            let current = description[kIOPSCurrentCapacityKey] as? Int,
            let max = description[kIOPSMaxCapacityKey] as? Int, max > 0
        else { return nil }
        let smart = Self.smartBattery()
        let health: Int? = {
            guard let raw = smart["AppleRawMaxCapacity"] as? Int, let design = smart["DesignCapacity"] as? Int, design > 0 else { return nil }
            return Int((Double(raw) / Double(design) * 100).rounded())
        }()
        return BatteryInfo(
            percent: current * 100 / max,
            isCharging: description[kIOPSIsChargingKey] as? Bool ?? false,
            onAC: (description[kIOPSPowerSourceStateKey] as? String) == kIOPSACPowerValue,
            cycles: smart["CycleCount"] as? Int,
            healthPercent: health
        )
    }

    private static func smartBattery() -> [String: Any] {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return [:] }
        defer { IOObjectRelease(service) }
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == KERN_SUCCESS else { return [:] }
        return properties?.takeRetainedValue() as? [String: Any] ?? [:]
    }
}
