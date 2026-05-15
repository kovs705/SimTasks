import AppKit
import SwiftUI

@MainActor
final class FloatingPanelController {
    private let panel: FloatingPanel
    private var animationTimer: Timer?
    private var targetFrame: NSRect?

    init<Content: View>(rootView: Content) {
        panel = FloatingPanel(
            contentRect: NSRect(x: 80, y: 80, width: 370, height: 620),
            styleMask: [.closable, .fullSizeContentView, .resizable, .titled, .utilityWindow],
            backing: .buffered,
            defer: false
        )
        panel.contentViewController = NSHostingController(rootView: rootView)
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.hidesOnDeactivate = false
        panel.isFloatingPanel = true
        panel.isMovableByWindowBackground = true
        panel.level = .statusBar
        panel.minSize = NSSize(width: 340, height: 520)
        panel.title = "SimTasks"
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.standardWindowButton(.miniaturizeButton)?.isHidden = true
        panel.standardWindowButton(.zoomButton)?.isHidden = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
    }

    func show() {
        panel.orderFrontRegardless()
    }

    func placeNearSimulator(windowFrame: CGRect) {
        let targetFrame = panelTargetFrame(near: windowFrame)
        guard !panel.frame.isApproximatelyEqual(to: targetFrame) else {
            panel.orderFrontRegardless()
            return
        }

        self.targetFrame = targetFrame
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            panel.setFrame(targetFrame, display: true)
        } else {
            startSmoothFollowTimer()
        }
        panel.orderFrontRegardless()
    }

    private func startSmoothFollowTimer() {
        guard animationTimer == nil else { return }

        let timer = Timer(timeInterval: 1 / 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.advanceSmoothFollow()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        animationTimer = timer
    }

    private func advanceSmoothFollow() {
        guard let targetFrame else {
            stopSmoothFollowTimer()
            return
        }

        let currentFrame = panel.frame
        guard !currentFrame.isApproximatelyEqual(to: targetFrame, tolerance: 0.8) else {
            panel.setFrame(targetFrame, display: true)
            self.targetFrame = nil
            stopSmoothFollowTimer()
            return
        }

        panel.setFrame(currentFrame.interpolated(to: targetFrame, progress: 0.32), display: true)
    }

    private func stopSmoothFollowTimer() {
        animationTimer?.invalidate()
        animationTimer = nil
    }

    private func panelTargetFrame(near simulatorFrame: CGRect) -> NSRect {
        let screen = NSScreen.screens.first { screen in
            screen.frame.intersects(simulatorFrame)
        } ?? NSScreen.main
        let visibleFrame = screen?.visibleFrame ?? NSScreen.screens.first?.visibleFrame ?? .zero
        let spacing = DesignMetrics.panelSpacing
        let placement = panelHorizontalPlacement(
            near: simulatorFrame,
            in: visibleFrame,
            spacing: spacing
        )
        let panelHeight = panel.frame.height

        let x = switch placement.side {
        case .left:
            simulatorFrame.minX - placement.width - spacing
        case .right:
            simulatorFrame.maxX + spacing
        }
        let y = (simulatorFrame.maxY - panelHeight).clamped(to: visibleFrame.minY...max(visibleFrame.minY, visibleFrame.maxY - panelHeight))

        return NSRect(x: x, y: y, width: placement.width, height: panelHeight)
    }

    private func panelHorizontalPlacement(
        near simulatorFrame: CGRect,
        in visibleFrame: CGRect,
        spacing: CGFloat
    ) -> (side: PanelSide, width: CGFloat) {
        let currentWidth = panel.frame.width
        let minimumWidth = panel.minSize.width
        let leftSpace = max(0, simulatorFrame.minX - visibleFrame.minX - spacing)
        let rightSpace = max(0, visibleFrame.maxX - simulatorFrame.maxX - spacing)

        if rightSpace >= currentWidth {
            return (.right, currentWidth)
        }

        if leftSpace >= currentWidth {
            return (.left, currentWidth)
        }

        if rightSpace >= minimumWidth || leftSpace >= minimumWidth {
            let side: PanelSide = rightSpace >= leftSpace ? .right : .left
            let availableWidth = side == .right ? rightSpace : leftSpace
            return (side, min(currentWidth, availableWidth))
        }

        return rightSpace >= leftSpace ? (.right, minimumWidth) : (.left, minimumWidth)
    }
}
