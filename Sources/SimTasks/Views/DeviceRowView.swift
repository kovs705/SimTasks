import SwiftUI

struct DeviceRowView: View {
    let device: SimulatorDeviceGroup
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Label(device.name, systemImage: device.state == "Booted" ? "iphone.gen3" : "iphone")
                .font(.caption)
                .lineLimit(2)

            Text(device.runtimeName)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(selectionBackground)
        .clipShape(RoundedRectangle(cornerRadius: DesignMetrics.cornerRadius))
    }

    private var selectionBackground: some ShapeStyle {
        isSelected ? AnyShapeStyle(.blue.opacity(0.18)) : AnyShapeStyle(.clear)
    }
}
