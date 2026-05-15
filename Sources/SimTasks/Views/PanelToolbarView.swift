import SwiftUI

struct PanelToolbarView: View {
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        HStack(spacing: DesignMetrics.rowSpacing) {
            VStack(alignment: .leading, spacing: 2) {
                Text("SimTasks")
                    .font(.headline)
                    .bold()
                Text(panelState.screenAccessGranted ? "Screen access ready" : "Screen access needed")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button("Allow Screen", systemImage: "rectangle.dashed.badge.record", action: actions.requestScreenAccess)
                .labelStyle(.iconOnly)
                .help("Allow Screen Recording so SimTasks can follow Simulator windows")
                .accessibilityLabel("Allow Screen Recording")

            Button("Refresh", systemImage: "arrow.clockwise") {
                Task {
                    await actions.refresh()
                }
            }
            .labelStyle(.iconOnly)
            .disabled(panelState.isRefreshing)
            .help("Refresh booted simulators and installed apps")
        }
        .buttonStyle(.borderless)
        .frame(minHeight: DesignMetrics.minimumControlSize)
    }
}
