import SwiftUI

struct TaskListView: View {
    let app: SimulatorAppGroup
    let actions: PanelActions

    private var todoTasks: [PlannedTask] {
        sortedTasks.filter { !$0.isDone }
    }

    private var doneTasks: [PlannedTask] {
        sortedTasks.filter(\.isDone)
    }

    private var sortedTasks: [PlannedTask] {
        app.tasks.sorted { $0.createdAt < $1.createdAt }
    }

    var body: some View {
        if sortedTasks.isEmpty {
            ContentUnavailableView(
                "No Tasks",
                systemImage: "checklist",
                description: Text("Add a simulator task for this app.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignMetrics.sectionSpacing) {
                    TaskSectionView(title: "Todo", tasks: todoTasks, actions: actions)
                    TaskSectionView(title: "Done", tasks: doneTasks, actions: actions)
                }
                .padding(.vertical, 2)
            }
        }
    }
}
