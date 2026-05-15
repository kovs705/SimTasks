import SwiftUI

struct AppChipView: View {
    let app: SimulatorAppGroup
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 8) {
            AppIconView(app: app, size: DesignMetrics.iconSize)

            VStack(alignment: .leading, spacing: 2) {
                Text(app.displayName)
                    .font(.caption)
                    .bold()
                    .lineLimit(1)
                Text(app.applicationType)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: 170)
        .background(isSelected ? .blue.opacity(0.18) : .white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: DesignMetrics.cornerRadius))
    }
}
