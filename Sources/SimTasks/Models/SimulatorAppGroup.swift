import Foundation
import SwiftData

@Model
final class SimulatorAppGroup {
    #Index<SimulatorAppGroup>([\.bundleIdentifier], [\.displayName])

    var bundleIdentifier: String
    var displayName: String
    var applicationType: String
    var bundlePath: String
    @Attribute(.externalStorage) var iconData: Data?
    var lastSeenAt: Date
    var device: SimulatorDeviceGroup?

    @Relationship(deleteRule: .cascade, inverse: \PlannedTask.application)
    var tasks: [PlannedTask]

    init(
        bundleIdentifier: String,
        displayName: String,
        applicationType: String,
        bundlePath: String,
        iconData: Data? = nil,
        lastSeenAt: Date = .now,
        device: SimulatorDeviceGroup? = nil,
        tasks: [PlannedTask] = []
    ) {
        self.bundleIdentifier = bundleIdentifier
        self.displayName = displayName
        self.applicationType = applicationType
        self.bundlePath = bundlePath
        self.iconData = iconData
        self.lastSeenAt = lastSeenAt
        self.device = device
        self.tasks = tasks
    }
}
