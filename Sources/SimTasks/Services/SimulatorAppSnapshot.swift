import Foundation

struct SimulatorAppSnapshot: Identifiable, Sendable {
    var id: String { bundleIdentifier }

    let bundleIdentifier: String
    let displayName: String
    let applicationType: String
    let bundlePath: String
    let iconData: Data?
}
