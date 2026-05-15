import Foundation

struct PanelActions {
    let refresh: () async -> Void
    let requestScreenAccess: () -> Void
    let selectDevice: (SimulatorDeviceGroup) -> Void
    let selectApp: (SimulatorAppGroup) -> Void
    let addTask: (SimulatorAppGroup) -> Void
    let toggleTask: (PlannedTask) -> Void
    let deleteTask: (PlannedTask) -> Void
    let cleanDoneTasks: (SimulatorAppGroup) -> Void
    let cleanAllTasks: (SimulatorAppGroup) -> Void
}
