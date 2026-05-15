import SwiftUI

struct TaskHeaderView: View {
    let app: SimulatorAppGroup
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        HStack(spacing: DesignMetrics.rowSpacing) {
            AppIconView(app: app, size: 34)

            VStack(alignment: .leading, spacing: 2) {
                Text(app.displayName)
                    .font(.headline)
                    .lineLimit(1)
                Text(app.bundleIdentifier)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Button("Clean Tasks", systemImage: "trash", action: showCleanConfirmation)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderless)
                .help("Clean done tasks or all tasks")
        }
        .frame(minHeight: DesignMetrics.minimumControlSize)
    }

    private func showCleanConfirmation() {
        panelState.showsCleanConfirmation = true
    }
}
