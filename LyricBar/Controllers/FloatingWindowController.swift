import AppKit
import SwiftUI
import Combine

/// NSPanel subclass with native resize behavior.
/// Uses .titled for system-managed resize cursors, hides traffic light buttons.
private class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

class FloatingWindowController {
    private var panel: NSPanel?
    let viewModel: LyricsViewModel
    private var opacityObserver: AnyCancellable?

    init(viewModel: LyricsViewModel) {
        self.viewModel = viewModel
    }

    func showWindow() {
        if panel != nil { return }

        let panel = FloatingPanel(
            contentRect: NSRect(x: 0, y: 0, width: 360, height: 280),
            styleMask: [.nonactivatingPanel, .titled, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true
        panel.hasShadow = true
        panel.titlebarAppearsTransparent = true
        panel.titleVisibility = .hidden
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.minSize = NSSize(width: 200, height: 150)

        // Hide traffic light buttons — we use .titled for native resize cursors only
        panel.standardWindowButton(.closeButton)?.isHidden = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true

        // Glassmorphism: vibrancy effect
        let visualEffect = NSVisualEffectView(frame: panel.contentView!.bounds)
        visualEffect.autoresizingMask = [.width, .height]
        visualEffect.material = .hudWindow
        visualEffect.blendingMode = .behindWindow
        visualEffect.state = .active
        visualEffect.wantsLayer = true
        visualEffect.layer?.cornerRadius = 16
        visualEffect.layer?.masksToBounds = true

        panel.contentView?.addSubview(visualEffect)

        let hostingView = NSHostingView(rootView: FloatingLyricsView(viewModel: viewModel))
        hostingView.frame = panel.contentView!.bounds
        hostingView.autoresizingMask = [.width, .height]
        panel.contentView?.addSubview(hostingView)

        // Restore saved frame or center
        let savedX = UserDefaults.standard.double(forKey: "windowX")
        let savedY = UserDefaults.standard.double(forKey: "windowY")
        let savedW = UserDefaults.standard.double(forKey: "windowW")
        let savedH = UserDefaults.standard.double(forKey: "windowH")
        if savedW > 0 && savedH > 0 {
            panel.setFrame(NSRect(x: savedX, y: savedY, width: savedW, height: savedH), display: true)
        } else if savedX != 0 || savedY != 0 {
            panel.setFrameOrigin(NSPoint(x: savedX, y: savedY))
        } else {
            panel.center()
        }

        // Apply saved opacity
        let savedOpacity = UserDefaults.standard.double(forKey: "overlayOpacity")
        panel.alphaValue = savedOpacity > 0 ? savedOpacity : 1.0

        // Observe opacity changes via UserDefaults.didChangeNotification
        opacityObserver = NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)
            .sink { [weak panel] _ in
                let opacity = UserDefaults.standard.double(forKey: "overlayOpacity")
                panel?.alphaValue = opacity > 0 ? opacity : 1.0
            }

        panel.orderFront(nil)
        self.panel = panel

        // Save frame on move or resize
        let saveFrame: (Notification) -> Void = { [weak panel] _ in
            guard let frame = panel?.frame else { return }
            UserDefaults.standard.set(frame.origin.x, forKey: "windowX")
            UserDefaults.standard.set(frame.origin.y, forKey: "windowY")
            UserDefaults.standard.set(frame.size.width, forKey: "windowW")
            UserDefaults.standard.set(frame.size.height, forKey: "windowH")
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification, object: panel, queue: .main, using: saveFrame
        )
        NotificationCenter.default.addObserver(
            forName: NSWindow.didResizeNotification, object: panel, queue: .main, using: saveFrame
        )

        // When the panel is ordered out (e.g. by the hide button), nil our reference
        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: panel, queue: .main
        ) { [weak self] _ in
            self?.panel = nil
        }
    }

    func hideWindow() {
        panel?.orderOut(nil)
        panel = nil
    }

    func toggleWindow() {
        if panel?.isVisible == true {
            hideWindow()
        } else {
            showWindow()
        }
    }
}
