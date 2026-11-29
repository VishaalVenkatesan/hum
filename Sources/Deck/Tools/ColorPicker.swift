import AppKit

@MainActor
enum ColorPicker {
    static func pick() async -> String? {
        await withCheckedContinuation { continuation in
            NSColorSampler().show { color in
                guard let rgb = color?.usingColorSpace(.sRGB) else {
                    continuation.resume(returning: nil)
                    return
                }
                let hex = String(
                    format: "#%02X%02X%02X",
                    Int((rgb.redComponent * 255).rounded()),
                    Int((rgb.greenComponent * 255).rounded()),
                    Int((rgb.blueComponent * 255).rounded())
                )
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(hex, forType: .string)
                continuation.resume(returning: hex)
            }
        }
    }
}
