import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\SimulatorDeviceGroup.lastSeenAt, order: .reverse)])
    private var devices: [SimulatorDeviceGroup]
    @State private var panelState = PanelState()

    var body: some View {
        PanelShellView(
            devices: devices,
            panelState: panelState,
            actions: PanelActions(
                refresh: refresh,
                requestScreenAccess: requestScreenAccess,
                selectDevice: selectDevice,
                selectApp: selectApp,
                addTask: addTask,
                toggleTask: toggleTask,
                deleteTask: deleteTask,
                cleanDoneTasks: cleanDoneTasks,
                cleanAllTasks: cleanAllTasks
            )
        )
        .task {
            await refresh()
        }
        .onChange(of: devices.map(\.udid)) {
            panelState.selectInitialItems(from: devices)
        }
    }

    private func refresh() async {
        guard !panelState.isRefreshing else { return }

        panelState.isRefreshing = true
        panelState.statusMessage = "Reading simulators"
        defer { panelState.isRefreshing = false }

        do {
            let snapshots = try await SimulatorDiscoveryService().discover()
            try SimulatorModelSyncService(modelContext: modelContext).sync(snapshots)
            panelState.selectInitialItems(from: devices)
            panelState.screenAccessGranted = ScreenRecordingPermission.isGranted
            panelState.statusMessage = snapshots.isEmpty ? "Boot a simulator to begin" : "Synced \(snapshots.count) device group"
        } catch {
            panelState.statusMessage = error.localizedDescription
        }
    }

    private func requestScreenAccess() {
        ScreenRecordingPermission.request()
        panelState.screenAccessGranted = ScreenRecordingPermission.isGranted
    }

    private func selectDevice(_ device: SimulatorDeviceGroup) {
        panelState.selectedDeviceUDID = device.udid
        panelState.selectedAppBundleIdentifier = panelState.sortedApplications(for: device).first?.bundleIdentifier
    }

    private func selectApp(_ app: SimulatorAppGroup) {
        panelState.selectedAppBundleIdentifier = app.bundleIdentifier
    }

    private func addTask(to app: SimulatorAppGroup) {
        let title = panelState.draftTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        let task = PlannedTask(title: title, application: app)
        modelContext.insert(task)
        app.tasks.append(task)
        panelState.draftTaskTitle = ""
        saveChanges(status: "Task added")
    }

    private func toggleTask(_ task: PlannedTask) {
        task.isDone.toggle()
        task.completedAt = task.isDone ? .now : nil
        saveChanges(status: task.isDone ? "Marked done" : "Moved to todo")
    }

    private func deleteTask(_ task: PlannedTask) {
        modelContext.delete(task)
        saveChanges(status: "Task deleted")
    }

    private func cleanDoneTasks(for app: SimulatorAppGroup) {
        app.tasks
            .filter(\.isDone)
            .forEach(modelContext.delete)
        saveChanges(status: "Done tasks cleaned")
    }

    private func cleanAllTasks(for app: SimulatorAppGroup) {
        app.tasks.forEach(modelContext.delete)
        saveChanges(status: "All tasks cleaned")
    }

    private func saveChanges(status: String) {
        do {
            try modelContext.save()
            panelState.statusMessage = status
        } catch {
            panelState.statusMessage = error.localizedDescription
        }
    }
}
