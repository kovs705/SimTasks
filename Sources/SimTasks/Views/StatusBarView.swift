import SwiftUI

struct StatusBarView: View {
    let message: String

    var body: some View {
        HStack {
            Label(message, systemImage: "circle.fill")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer()
        }
        .frame(minHeight: 22)
    }
}
