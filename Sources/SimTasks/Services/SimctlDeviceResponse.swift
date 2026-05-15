import Foundation

struct SimctlDeviceResponse: Decodable {
    let devices: [String: [SimctlDevice]]
}
