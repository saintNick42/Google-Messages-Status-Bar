import AppKit
import SwiftUI

/// NSPanel subclass so Escape hides it, and it can become key (needed for typing/dragging)
final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) {
        orderOut(nil) // Escape hides the panel instead of beeping
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var panel: FloatingPanel!
    let store = WebViewStore() // owned here so the webview/session survives show/hide

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "message.fill", accessibilityDescription: "Messages")
            button.action = #selector(togglePanel)
            button.target = self
        }

        let contentView = GoogleMessagesView(store: store) { [weak self] in
            self?.panel.orderOut(nil)
        }
        .frame(width: 420, height: 640)

        let hosting = NSHostingController(rootView: contentView)
        hosting.view.frame = NSRect(x: 0, y: 0, width: 420, height: 640)

        panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 420, height: 640),
            styleMask: [.titled, .nonactivatingPanel, .utilityWindow, .resizable],
            backing: .buffered,
            defer: false
        )
        panel.contentViewController = hosting
        panel.setContentSize(NSSize(width: 420, height: 640))
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.closeButton)?.isHidden = true
    }

    @objc func togglePanel() {
        if panel.isVisible {
            panel.orderOut(nil)
        } else {
            positionPanel()
            panel.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func positionPanel() {
        guard let button = statusItem.button, let buttonWindow = button.window else { return }
        let buttonFrame = buttonWindow.frame
        let size = panel.frame.size
        let x = buttonFrame.midX - size.width / 2
        let y = buttonFrame.minY - size.height - 4
        panel.setFrameOrigin(NSPoint(x: x, y: y))
    }
}
