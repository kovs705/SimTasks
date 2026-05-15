import AppKit
import Foundation

struct SimulatorDiscoveryService {
    private let processRunner = ProcessRunner()
    private let simctlURL = URL(fileURLWithPath: "/usr/bin/xcrun")

    func discover() async throws -> [(device: SimulatorDeviceSnapshot, applications: [SimulatorAppSnapshot])] {
        let devices = try await listDevices()
        var result: [(SimulatorDeviceSnapshot, [SimulatorAppSnapshot])] = []

        for device in devices where device.isBooted {
            let applications = try await listApplications(for: device.udid)
            result.append((device, applications))
        }

        return result
    }

    private func listDevices() async throws -> [SimulatorDeviceSnapshot] {
        let data = try await processRunner.run(simctlURL, arguments: ["simctl", "list", "devices", "--json"])
        let response = try JSONDecoder().decode(SimctlDeviceResponse.self, from: data)

        return response.devices.flatMap { runtimeName, devices in
            devices
                .filter(\.isAvailable)
                .map {
                    SimulatorDeviceSnapshot(
                        udid: $0.udid,
                        name: $0.name,
                        runtimeName: runtimeName.replacingOccurrences(of: "com.apple.CoreSimulator.SimRuntime.", with: ""),
                        state: $0.state
                    )
                }
        }
        .sorted {
            if $0.isBooted != $1.isBooted {
                return $0.isBooted
            }

            return $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    private func listApplications(for udid: String) async throws -> [SimulatorAppSnapshot] {
        let data = try await processRunner.run(simctlURL, arguments: ["simctl", "listapps", udid])
        guard let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: [String: Any]] else {
            throw SimctlError.invalidResponse
        }

        var applications: [SimulatorAppSnapshot] = []

        for (bundleIdentifier, info) in plist {
            guard let applicationType = info["ApplicationType"] as? String else { continue }
            let displayName = (info["CFBundleDisplayName"] as? String)
                ?? (info["CFBundleName"] as? String)
                ?? bundleIdentifier
            let bundlePath = info["Path"] as? String ?? ""
            let iconData = await iconData(forBundlePath: bundlePath)

            applications.append(SimulatorAppSnapshot(
                bundleIdentifier: bundleIdentifier,
                displayName: displayName,
                applicationType: applicationType,
                bundlePath: bundlePath,
                iconData: iconData
            ))
        }

        return applications.sorted {
            if $0.applicationType != $1.applicationType {
                return $0.applicationType == "User"
            }

            return $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending
        }
    }

    @MainActor
    private func iconData(forBundlePath bundlePath: String) -> Data? {
        guard !bundlePath.isEmpty else { return nil }

        let icon = NSWorkspace.shared.icon(forFile: bundlePath)
        icon.size = NSSize(width: 64, height: 64)

        guard
            let tiffData = icon.tiffRepresentation,
            let bitmap = NSBitmapImageRep(data: tiffData)
        else {
            return nil
        }

        return bitmap.representation(using: .png, properties: [:])
    }
}
