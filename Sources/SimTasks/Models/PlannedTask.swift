import Foundation
import SwiftData

@Model
final class PlannedTask {
    #Index<PlannedTask>([\.isDone], [\.createdAt])

    var title: String
    var isDone: Bool
    var createdAt: Date
    var completedAt: Date?
    var application: SimulatorAppGroup?

    init(
        title: String,
        isDone: Bool = false,
        createdAt: Date = .now,
        completedAt: Date? = nil,
        application: SimulatorAppGroup? = nil
    ) {
        self.title = title
        self.isDone = isDone
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.application = application
    }
}
