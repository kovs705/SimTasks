import Foundation

enum SimctlError: LocalizedError {
    case commandFailed(String)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .commandFailed(let message):
            message.isEmpty ? "simctl command failed." : message
        case .invalidResponse:
            "simctl returned data SimTasks could not read."
        }
    }
}
