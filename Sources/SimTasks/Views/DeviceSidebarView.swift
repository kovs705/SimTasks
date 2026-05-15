import SwiftUI

struct DeviceSidebarView: View {
    let devices: [SimulatorDeviceGroup]
    let selectedUDID: String?
    let selectDevice: (SimulatorDeviceGroup) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DesignMetrics.rowSpacing) {
            Text("Devices")
                .font(.subheadline)
                .bold()

            ForEach(devices) { device in
                Button(action: { selectDevice(device) }) {
                    DeviceRowView(device: device, isSelected: device.udid == selectedUDID)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(device.name), \(device.state)")
            }

            Spacer()
        }
    }
}
