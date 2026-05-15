import SwiftUI

struct TaskSectionView: View {
    let title: String
    let tasks: [PlannedTask]
    let actions: PanelActions

    var body: some View {
        if !tasks.isEmpty {
            VStack(alignment: .leading, spacing: DesignMetrics.rowSpacing) {
                Text(title)
                    .font(.subheadline)
                    .bold()

                ForEach(tasks) { task in
                    TaskRowView(task: task, actions: actions)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
