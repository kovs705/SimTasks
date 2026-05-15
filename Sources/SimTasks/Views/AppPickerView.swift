import SwiftUI

struct AppPickerView: View {
    let applications: [SimulatorAppGroup]
    let selectedBundleIdentifier: String?
    let selectApp: (SimulatorAppGroup) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: DesignMetrics.rowSpacing) {
                ForEach(applications) { app in
                    Button(action: { selectApp(app) }) {
                        AppChipView(app: app, isSelected: app.bundleIdentifier == selectedBundleIdentifier)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(app.displayName)
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .frame(minHeight: 52)
    }
}
