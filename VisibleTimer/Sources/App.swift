import SwiftUI
import AppKit

@MainActor
final class PanelController: NSObject {
    private var panel: NSPanel?
    private let model: TimerModel
    init(model: TimerModel) { self.model = model }

    var isVisible: Bool { panel != nil }
    func toggle() { panel == nil ? show() : hide() }

    private func show() {
        let host = NSHostingView(rootView: PanelDiscView(model: model))
        let p = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 240, height: 240),
                        styleMask: [.nonactivatingPanel, .fullSizeContentView, .resizable],
                        backing: .buffered, defer: false)
        p.level = .floating
        p.isFloatingPanel = true
        p.hidesOnDeactivate = false
        p.isMovableByWindowBackground = true
        p.backgroundColor = .clear
        p.hasShadow = true
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        p.isReleasedWhenClosed = false
        // Lock content to a square so the disc scales proportionally on resize.
        p.contentAspectRatio = NSSize(width: 1, height: 1)
        p.contentMinSize = NSSize(width: 140, height: 140)
        p.contentMaxSize = NSSize(width: 640, height: 640)
        p.contentView = host
        p.center(); p.orderFrontRegardless()
        panel = p
    }
    private func hide() { panel?.orderOut(nil); panel = nil }
}

/// Wraps the disc so the floating panel picks up the light/dark toggle live.
private struct PanelDiscView: View {
    @ObservedObject var model: TimerModel
    var body: some View {
        DiscView(model: model, theme: model.panelLight ? .light : .dark)
            .frame(minWidth: 140, minHeight: 140)
    }
}

@main
struct VisibleTimerApp: App {
    @StateObject private var model = TimerModel.shared
    @State private var panel: PanelController?

    var body: some Scene {
        MenuBarExtra {
            ContentView(model: model, onTogglePanel: togglePanel)
        } label: {
            Image(systemName: "timer")
            Text(model.clock)
        }
        .menuBarExtraStyle(.window)
    }

    private func togglePanel() {
        if panel == nil { panel = PanelController(model: model) }
        panel?.toggle()
    }
}
