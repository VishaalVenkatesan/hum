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
        panel.setFrame(NSRect(x: frame.maxX - size.width - 12, y: frame.maxY - size.height - 12, width: size.width, height: size.height), display: true)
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
        VStack(spacing: 8) {
            ForEach(model.toasts) { toast in
                ToastCard(toast: toast, onActivate: { onActivate(toast) }, onClose: { onClose(toast.id) })
            }
        }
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
        case .good: Brutal.accent
        case .alert: Brutal.alert
        case .info: Brutal.ink
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(toast.tag)
                .font(Brutal.label(9))
                .frame(width: 56, height: 20)
                .foregroundStyle(Brutal.background)
                .background(toneColor)
            VStack(alignment: .leading, spacing: 3) {
                Text(toast.title)
                    .font(Brutal.mono(12, .bold))
                    .foregroundStyle(Brutal.ink)
                    .lineLimit(1)
                Text(toast.body)
                    .font(Brutal.mono(10))
                    .foregroundStyle(Brutal.dim)
                    .lineLimit(2)
                if toast.action != nil {
                    Text("CLICK TO JUMP")
                        .font(Brutal.label(9))
                        .foregroundStyle(toneColor)
                        .padding(.top, 2)
                }
            }
            Spacer(minLength: 0)
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Brutal.ink)
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Brutal.background)
        .overlay(Rectangle().strokeBorder(isHovering ? toneColor : Brutal.ink, lineWidth: Brutal.border))
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .onTapGesture(perform: onActivate)
    }
}
