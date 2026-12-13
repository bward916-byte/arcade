import SwiftUI

// A picture and its words side by side and centred together. Inside a list, the usual label pushes its words to one
// side to line the pictures up in a column, which leaves a button's words off centre.
struct CenteredLabel: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) { configuration.icon; configuration.title }
    }
}

// A box to type in never carries its own name or instructions inside it. Its name sits above it, small, and any example
// sits under it, so the words are still there once typing starts.
extension View {
    func labeled(_ label: String, hint: String = "") -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(.caption.weight(.semibold)).foregroundColor(.secondary)
            self.accessibilityLabel(label)
            if !hint.isEmpty { Text(hint).font(.caption).foregroundColor(.secondary) }
        }
    }
}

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
                .labelStyle(CenteredLabel())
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
