import AppKit
import CoreGraphics
import Foundation

@MainActor
final class SimulatorWindowTracker {
    private weak var panelController: FloatingPanelController?
    private var timer: Timer?
    private var lastSimulatorFrame: CGRect?

    init(panelController: FloatingPanelController) {
        self.panelController = panelController
    }

    func start() {
        stop()
        let timer = Timer(timeInterval: 0.12, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updatePanelPosition()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        updatePanelPosition()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    private func updatePanelPosition() {
        guard let simulatorFrame = findSimulatorWindowFrame() else { return }
        guard lastSimulatorFrame?.isApproximatelyEqual(to: simulatorFrame) != true else { return }

        lastSimulatorFrame = simulatorFrame
        panelController?.placeNearSimulator(windowFrame: simulatorFrame)
    }

    private func findSimulatorWindowFrame() -> CGRect? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let windows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }

        return windows.compactMap(simulatorWindowFrame(from:))
            .max { lhs, rhs in
                simulatorWindowScore(for: lhs) < simulatorWindowScore(for: rhs)
            }
    }

    private func simulatorWindowFrame(from info: [String: Any]) -> CGRect? {
        guard
            let ownerName = info[kCGWindowOwnerName as String] as? String,
            ownerName.localizedCaseInsensitiveContains("Simulator"),
            (info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 1 > 0,
            let bounds = info[kCGWindowBounds as String] as? [String: Any],
            let x = cgFloatValue(for: "X", in: bounds),
            let y = cgFloatValue(for: "Y", in: bounds),
            let width = cgFloatValue(for: "Width", in: bounds),
            let height = cgFloatValue(for: "Height", in: bounds),
            width > 240,
            height > 240
        else {
            return nil
        }

        return convertToAppKitFrame(CGRect(x: x, y: y, width: width, height: height))
    }

    private func convertToAppKitFrame(_ coreGraphicsFrame: CGRect) -> CGRect {
        let screen = NSScreen.screens.first { screen in
            let flippedY = screen.frame.maxY - coreGraphicsFrame.maxY
            let candidate = CGRect(
                x: coreGraphicsFrame.minX,
                y: flippedY,
                width: coreGraphicsFrame.width,
                height: coreGraphicsFrame.height
            )
            return screen.frame.intersects(candidate)
        } ?? NSScreen.main

        let screenFrame = screen?.frame ?? .zero
        return CGRect(
            x: coreGraphicsFrame.minX,
            y: screenFrame.maxY - coreGraphicsFrame.maxY,
            width: coreGraphicsFrame.width,
            height: coreGraphicsFrame.height
        )
    }

    private func simulatorWindowScore(for frame: CGRect) -> CGFloat {
        let portraitBonus: CGFloat = frame.height > frame.width ? 1_000_000 : 0
        return frame.area + portraitBonus
    }

    private func cgFloatValue(for key: String, in bounds: [String: Any]) -> CGFloat? {
        if let value = bounds[key] as? CGFloat {
            return value
        }

        if let value = bounds[key] as? NSNumber {
            return CGFloat(value.doubleValue)
        }

        return nil
    }
}
