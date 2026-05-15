import SwiftUI

struct PanelShellView: View {
    let devices: [SimulatorDeviceGroup]
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)
            .overlay {
                VStack(spacing: DesignMetrics.sectionSpacing) {
                    PanelToolbarView(panelState: panelState, actions: actions)
                    PanelContentView(devices: devices, panelState: panelState, actions: actions)
                    StatusBarView(message: panelState.statusMessage)
                }
                .padding(DesignMetrics.outerPadding)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .frame(minWidth: 340, minHeight: 520)
            .onAppear {
                panelState.selectInitialItems(from: devices)
            }
    }
}
