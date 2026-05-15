import Foundation

@MainActor
@Observable
final class PanelState {
    var selectedDeviceUDID: String?
    var selectedAppBundleIdentifier: String?
    var draftTaskTitle = ""
    var isRefreshing = false
    var statusMessage = "Ready"
    var showsCleanConfirmation = false
    var screenAccessGranted = ScreenRecordingPermission.isGranted

    func selectInitialItems(from devices: [SimulatorDeviceGroup]) {
        if selectedDeviceUDID == nil {
            selectedDeviceUDID = devices.first?.udid
        }

        guard let device = selectedDevice(in: devices) else {
            selectedAppBundleIdentifier = nil
            return
        }

        if selectedApp(in: device) == nil {
            selectedAppBundleIdentifier = sortedApplications(for: device).first?.bundleIdentifier
        }
    }

    func selectedDevice(in devices: [SimulatorDeviceGroup]) -> SimulatorDeviceGroup? {
        devices.first { $0.udid == selectedDeviceUDID } ?? devices.first
    }

    func selectedApp(in device: SimulatorDeviceGroup) -> SimulatorAppGroup? {
        sortedApplications(for: device).first { $0.bundleIdentifier == selectedAppBundleIdentifier }
            ?? sortedApplications(for: device).first
    }

    func sortedApplications(for device: SimulatorDeviceGroup) -> [SimulatorAppGroup] {
        device.applications.sorted {
            if $0.applicationType != $1.applicationType {
                return $0.applicationType == "User"
            }

            return $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending
        }
    }
}
