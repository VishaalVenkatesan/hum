import AppKit
import Vision

enum ScreenText {
    enum Outcome {
        case copied(lines: Int)
        case nothingFound
        case cancelled
        case failed
    }

    static func captureAndCopy() async -> Outcome {
        let url = FileManager.default.temporaryDirectory.appending(path: "deck-text-\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: url) }
        _ = await Shell.run("/usr/sbin/screencapture", ["-i", "-x", url.path])
        guard FileManager.default.fileExists(atPath: url.path) else { return .cancelled }
        guard let image = NSImage(contentsOf: url)?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return .failed }
        let lines = await recognize(image)
        guard !lines.isEmpty else { return .nothingFound }
        await MainActor.run {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(lines.joined(separator: "\n"), forType: .string)
        }
        return .copied(lines: lines.count)
    }

    private static func recognize(_ image: CGImage) async -> [String] {
        await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            try? VNImageRequestHandler(cgImage: image).perform([request])
            return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
        }.value
    }
}
