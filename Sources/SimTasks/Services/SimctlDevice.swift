import Foundation

struct SimctlDevice: Decodable {
    let name: String
    let udid: String
    let state: String
    let isAvailable: Bool
}
