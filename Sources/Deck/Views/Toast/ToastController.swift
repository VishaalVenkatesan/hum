import AppKit
import Observation
import SwiftUI

struct Toast: Identifiable {
    enum Tone {
        case good
        case alert
        case info
    }

    let id = UUID()
    let tag: String
    let title: String
    let body: String
    let tone: Tone
    let lifetime: Duration
    let action: (@MainActor () -> Void)?
}

@MainActor
@Observable
final class ToastModel {
    var toasts: [Toast] = []
}

@MainActor
final class ToastController {
    private let model = ToastModel()
    private var panel: NSPanel?
    private var hosting: NSHostingView<ToastStack>?

    private static let width: CGFloat = 340
    private static let maxVisible = 4

    func show(_ toast: Toast) {
        model.toasts.insert(toast, at: 0)
        if model.toasts.count > Self.maxVisible {
            model.toasts.removeLast(model.toasts.count - Self.maxVisible)
        }
        scheduleLayout()
        Task { [weak self] in
            try? await Task.sleep(for: toast.lifetime)
            self?.dismiss(toast.id)
        }
    }

    func dismiss(_ id: UUID) {
        model.toasts.removeAll { $0.id == id }
        scheduleLayout()
    }

    private func activate(_ toast: Toast) {
        dismiss(toast.id)
        toast.action?()
    }

    private func scheduleLayout() {
        DispatchQueue.main.async { [weak self] in
            MainActor.assumeIsolated { self?.layout() }
        }
    }

    private func layout() {
        let panel = panel ?? makePanel()
        self.panel = panel
        guard !model.toasts.isEmpty, let hosting, let screen = NSScreen.main else {
            panel.orderOut(nil)
            return
        }
        hosting.layoutSubtreeIfNeeded()
        let size = NSSize(width: Self.width, height: hosting.fittingSize.height)
        let frame = screen.visibleFrame
        panel.setFrame(NSRect(x: frame.maxX - size.width - 2, y: frame.maxY - size.height - 2, width: size.width, height: size.height), display: true)
        panel.orderFrontRegardless()
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: Self.width, height: 80),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .statusBar
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        let stack = ToastStack(
            model: model,
            onActivate: { [weak self] toast in self?.activate(toast) },
            onClose: { [weak self] id in self?.dismiss(id) }
        )
        let hosting = NSHostingView(rootView: stack)
        hosting.sizingOptions = [.intrinsicContentSize]
        panel.contentView = hosting
        self.hosting = hosting
        return panel
    }
}

struct ToastStack: View {
    let model: ToastModel
    let onActivate: (Toast) -> Void
    let onClose: (UUID) -> Void

    var body: some View {
        VStack(spacing: 6) {
            ForEach(model.toasts) { toast in
                ToastCard(toast: toast, onActivate: { onActivate(toast) }, onClose: { onClose(toast.id) })
            }
        }
        .padding(.vertical, 10)
        .frame(width: 340)
        .environment(\.colorScheme, .dark)
    }
}

private struct ToastCard: View {
    let toast: Toast
    let onActivate: () -> Void
    let onClose: () -> Void

    @State private var isHovering = false

    private var toneColor: Color {
        switch toast.tone {
        case .good: Theme.ink
        case .alert: Theme.warning
        case .info: Theme.ink
        }
    }

    private var toneSymbol: String {
        switch toast.tone {
        case .good: "checkmark"
        case .alert: "exclamationmark.triangle"
        case .info: "bell"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: toneSymbol)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(toneColor)
                .frame(width: 18)
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(toast.title)
                        .font(Theme.text(13, .semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(toast.tag)
                        .font(Theme.text(11, .medium))
                        .foregroundStyle(Theme.secondary)
                }
                Text(toast.body)
                    .font(Theme.text(12))
                    .foregroundStyle(Theme.secondary)
                    .lineLimit(2)
                if toast.action != nil {
                    Text("Click to jump")
                        .font(Theme.text(11))
                        .foregroundStyle(Theme.tertiary)
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
            RemoveButton(isVisible: isHovering, action: onClose)
        }
        .padding(12)
        .background(Theme.background.opacity(0.4), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .glass(in: RoundedRectangle(cornerRadius: 14, style: .continuous), interactive: true)
        .padding(.horizontal, 10)
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .onTapGesture(perform: onActivate)
    }
}
