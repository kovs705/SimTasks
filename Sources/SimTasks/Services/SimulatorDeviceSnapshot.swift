import Foundation

struct SimulatorDeviceSnapshot: Identifiable, Sendable {
    var id: String { udid }

    let udid: String
    let name: String
    let runtimeName: String
    let state: String

    var isBooted: Bool {
        state == "Booted"
    }
}
