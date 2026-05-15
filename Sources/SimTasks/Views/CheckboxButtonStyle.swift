import SwiftUI

struct CheckboxButtonStyle: ButtonStyle {
    let isOn: Bool

    func makeBody(configuration: Configuration) -> some View {
        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
            .font(.title3)
            .foregroundStyle(isOn ? .green : .secondary)
            .frame(width: DesignMetrics.minimumControlSize, height: DesignMetrics.minimumControlSize)
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == CheckboxButtonStyle {
    static func checkbox(isOn: Bool) -> CheckboxButtonStyle {
        CheckboxButtonStyle(isOn: isOn)
    }
}
