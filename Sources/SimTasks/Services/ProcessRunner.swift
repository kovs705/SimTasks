import Foundation

struct ProcessRunner {
    func run(_ executableURL: URL, arguments: [String]) async throws -> Data {
        try await Task.detached(priority: .userInitiated) {
            let process = Process()
            let outputPipe = Pipe()
            let errorPipe = Pipe()

            process.executableURL = executableURL
            process.arguments = arguments
            process.standardOutput = outputPipe
            process.standardError = errorPipe

            try process.run()
            process.waitUntilExit()

            let output = outputPipe.fileHandleForReading.readDataToEndOfFile()
            if process.terminationStatus == 0 {
                return output
            }

            let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()
            let message = String(data: errorData, encoding: .utf8) ?? "Unknown simctl error"
            throw SimctlError.commandFailed(message.trimmingCharacters(in: .whitespacesAndNewlines))
        }.value
    }
}
