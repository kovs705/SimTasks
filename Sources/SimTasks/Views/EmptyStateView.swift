import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "No Booted Simulator",
            systemImage: "iphone.slash",
            description: Text("Boot a simulator, then refresh.")
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
