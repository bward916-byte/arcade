import SwiftUI

// The one look for every button that sits in a form or a list: a filled, full-width bar, never bare coloured text.
// strong is the main action on the screen; the softer kind is for everything else. compact is for small buttons side by side.
struct WideButton: ButtonStyle {
    var strong = true
    var danger = false
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        Face(configuration: configuration, strong: strong, danger: danger, compact: compact)
    }

    private struct Face: View {
        let configuration: ButtonStyleConfiguration
        let strong: Bool
        let danger: Bool
        let compact: Bool
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            let colour = danger ? Color.red : Theme.primary
            configuration.label
                .font((compact ? Font.footnote : Font.subheadline).weight(.semibold))
                .multilineTextAlignment(.center)
                .frame(maxWidth: compact ? nil : .infinity)
                .padding(.vertical, compact ? 6 : 11).padding(.horizontal, compact ? 12 : 14)
                .foregroundColor(strong ? .white : colour)
                .background(strong ? colour : colour.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: compact ? 9 : 12, style: .continuous))
                .opacity(!enabled ? 0.45 : configuration.isPressed ? 0.7 : 1)
        }
    }
}
