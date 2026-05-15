import AppKit
import SwiftUI

struct AppIconView: View {
    let app: SimulatorAppGroup
    let size: CGFloat

    var body: some View {
        Group {
            if let iconData = app.iconData, let image = NSImage(data: iconData) {
                Image(nsImage: image)
                    .resizable()
            } else {
                Image(systemName: "app.dashed")
                    .resizable()
                    .scaledToFit()
                    .padding(7)
                    .foregroundStyle(.white)
                    .background(.blue.gradient)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: DesignMetrics.compactCornerRadius))
        .accessibilityHidden(true)
    }
}
