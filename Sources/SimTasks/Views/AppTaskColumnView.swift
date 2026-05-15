import SwiftUI

struct AppTaskColumnView: View {
    let device: SimulatorDeviceGroup
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        VStack(spacing: DesignMetrics.sectionSpacing) {
            AppPickerView(
                applications: panelState.sortedApplications(for: device),
                selectedBundleIdentifier: panelState.selectedAppBundleIdentifier,
                selectApp: actions.selectApp
            )

            if let app = panelState.selectedApp(in: device) {
                TaskPlannerView(app: app, panelState: panelState, actions: actions)
            } else {
                ContentUnavailableView(
                    "No Apps Found",
                    systemImage: "square.grid.2x2",
                    description: Text("Install an app on this simulator, then refresh.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}
