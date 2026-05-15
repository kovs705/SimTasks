import SwiftUI

struct PanelContentView: View {
    let devices: [SimulatorDeviceGroup]
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        if devices.isEmpty {
            EmptyStateView()
        } else if let device = panelState.selectedDevice(in: devices) {
            HStack(alignment: .top, spacing: DesignMetrics.sectionSpacing) {
                DeviceSidebarView(
                    devices: devices,
                    selectedUDID: panelState.selectedDeviceUDID,
                    selectDevice: actions.selectDevice
                )
                .frame(width: 104)

                AppTaskColumnView(
                    device: device,
                    panelState: panelState,
                    actions: actions
                )
            }
        } else {
            EmptyStateView()
        }
    }
}
