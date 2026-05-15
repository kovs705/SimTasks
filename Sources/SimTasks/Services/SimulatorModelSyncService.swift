import Foundation
import SwiftData

@MainActor
struct SimulatorModelSyncService {
    let modelContext: ModelContext

    func sync(_ snapshots: [(device: SimulatorDeviceSnapshot, applications: [SimulatorAppSnapshot])]) throws {
        let now = Date()

        for snapshot in snapshots {
            let device = try upsertDevice(snapshot.device, seenAt: now)
            try syncApplications(snapshot.applications, for: device, seenAt: now)
        }

        try modelContext.save()
    }

    private func upsertDevice(_ snapshot: SimulatorDeviceSnapshot, seenAt: Date) throws -> SimulatorDeviceGroup {
        let udid = snapshot.udid
        let descriptor = FetchDescriptor<SimulatorDeviceGroup>(
            predicate: #Predicate { $0.udid == udid }
        )

        if let existingDevice = try modelContext.fetch(descriptor).first {
            existingDevice.name = snapshot.name
            existingDevice.runtimeName = snapshot.runtimeName
            existingDevice.state = snapshot.state
            existingDevice.lastSeenAt = seenAt
            return existingDevice
        }

        let device = SimulatorDeviceGroup(
            udid: snapshot.udid,
            name: snapshot.name,
            runtimeName: snapshot.runtimeName,
            state: snapshot.state,
            lastSeenAt: seenAt
        )
        modelContext.insert(device)
        return device
    }

    private func syncApplications(
        _ snapshots: [SimulatorAppSnapshot],
        for device: SimulatorDeviceGroup,
        seenAt: Date
    ) throws {
        let existingApps = device.applications.reduce(into: [String: SimulatorAppGroup]()) { result, app in
            result[app.bundleIdentifier] = app
        }

        for snapshot in snapshots {
            if let existingApp = existingApps[snapshot.bundleIdentifier] {
                existingApp.displayName = snapshot.displayName
                existingApp.applicationType = snapshot.applicationType
                existingApp.bundlePath = snapshot.bundlePath
                existingApp.iconData = snapshot.iconData
                existingApp.lastSeenAt = seenAt
            } else {
                let app = SimulatorAppGroup(
                    bundleIdentifier: snapshot.bundleIdentifier,
                    displayName: snapshot.displayName,
                    applicationType: snapshot.applicationType,
                    bundlePath: snapshot.bundlePath,
                    iconData: snapshot.iconData,
                    lastSeenAt: seenAt,
                    device: device
                )
                modelContext.insert(app)
                device.applications.append(app)
            }
        }
    }
}
