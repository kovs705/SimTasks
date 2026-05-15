import Foundation
import SwiftData

@Model
final class SimulatorDeviceGroup {
    #Index<SimulatorDeviceGroup>([\.udid], [\.name])

    @Attribute(.unique) var udid: String
    var name: String
    var runtimeName: String
    var state: String
    var lastSeenAt: Date

    @Relationship(deleteRule: .cascade, inverse: \SimulatorAppGroup.device)
    var applications: [SimulatorAppGroup]

    init(
        udid: String,
        name: String,
        runtimeName: String,
        state: String,
        lastSeenAt: Date = .now,
        applications: [SimulatorAppGroup] = []
    ) {
        self.udid = udid
        self.name = name
        self.runtimeName = runtimeName
        self.state = state
        self.lastSeenAt = lastSeenAt
        self.applications = applications
    }
}
