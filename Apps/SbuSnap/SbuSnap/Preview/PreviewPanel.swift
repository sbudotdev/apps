import AppKit
import SbuKit
import SwiftUI

/// A borderless window over everything that shows the preview and lets every click through.
final class PreviewPanel: PreviewShowing {
    private lazy var panel: NSPanel = {
        let panel = NSPanel(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .transient, .ignoresCycle, .fullScreenAuxiliary]
        panel.contentView = NSHostingView(rootView: PreviewShape())
        panel.alphaValue = 0
        return panel
    }()

    func show(_ frame: CGRect) {
        panel.setFrame(frame.flipped(mainDisplayHeight: ScreenDisplays.mainHeight), display: true)
        panel.orderFrontRegardless()
        fade(to: 1)
    }

    func hide() {
        guard panel.alphaValue > 0 else { return }
        fade(to: 0)
    }

    /// Opacity only, so Reduce Motion has nothing to remove but the time.
    private func fade(to alpha: CGFloat) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? 0 : SbuTheme.motionShort
            panel.animator().alphaValue = alpha
        }
    }
}
