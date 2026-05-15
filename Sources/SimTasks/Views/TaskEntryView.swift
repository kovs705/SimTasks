import SwiftUI

struct TaskEntryView: View {
    let app: SimulatorAppGroup
    @Binding var draftTitle: String
    let addTask: (SimulatorAppGroup) -> Void

    var body: some View {
        HStack(spacing: DesignMetrics.rowSpacing) {
            TextField("Add task", text: $draftTitle, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(1...3)
                .onSubmit(add)

            Button("Add Task", systemImage: "plus", action: add)
                .labelStyle(.iconOnly)
                .buttonStyle(.borderedProminent)
                .disabled(draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .help("Add task")
        }
        .frame(minHeight: DesignMetrics.minimumControlSize)
    }

    private func add() {
        addTask(app)
    }
}
