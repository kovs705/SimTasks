import AppKit
import SwiftData
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panelController: FloatingPanelController?
    private var windowTracker: SimulatorWindowTracker?
    private var modelContainer: ModelContainer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)

        do {
            let container = try ModelContainer(
                for: SimulatorDeviceGroup.self,
                SimulatorAppGroup.self,
                PlannedTask.self
            )
            modelContainer = container

            let rootView = RootView()
                .modelContainer(container)

            let panelController = FloatingPanelController(rootView: rootView)
            self.panelController = panelController
            panelController.show()

            let windowTracker = SimulatorWindowTracker(panelController: panelController)
            self.windowTracker = windowTracker
            windowTracker.start()

            NSApp.activate(ignoringOtherApps: true)
        } catch {
            let alert = NSAlert(error: error)
            alert.messageText = "SimTasks could not start"
            alert.runModal()
            NSApp.terminate(nil)
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        windowTracker?.stop()
    }
}
