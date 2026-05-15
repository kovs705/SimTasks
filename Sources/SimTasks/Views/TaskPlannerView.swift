import SwiftUI

struct TaskPlannerView: View {
    let app: SimulatorAppGroup
    @Bindable var panelState: PanelState
    let actions: PanelActions

    var body: some View {
        VStack(spacing: DesignMetrics.sectionSpacing) {
            TaskHeaderView(app: app, panelState: panelState, actions: actions)
            TaskEntryView(app: app, draftTitle: $panelState.draftTaskTitle, addTask: actions.addTask)
            TaskListView(app: app, actions: actions)
        }
        .confirmationDialog(
            "Clean tasks",
            isPresented: $panelState.showsCleanConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clean Done", role: .destructive) {
                actions.cleanDoneTasks(app)
            }
            Button("Clean All", role: .destructive) {
                actions.cleanAllTasks(app)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}
