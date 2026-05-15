import SwiftUI

struct TaskRowView: View {
    let task: PlannedTask
    let actions: PanelActions

    var body: some View {
        HStack(alignment: .top, spacing: DesignMetrics.rowSpacing) {
            Button(task.isDone ? "Mark Todo" : "Mark Done") {
                actions.toggleTask(task)
            }
            .buttonStyle(.checkbox(isOn: task.isDone))
            .accessibilityLabel(task.isDone ? "Mark task todo" : "Mark task done")

            Text(task.title)
                .font(.body)
                .strikethrough(task.isDone)
                .foregroundStyle(task.isDone ? .secondary : .primary)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button("Delete Task", systemImage: "trash") {
                actions.deleteTask(task)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .help("Delete task")
        }
        .padding(8)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: DesignMetrics.cornerRadius))
    }
}
