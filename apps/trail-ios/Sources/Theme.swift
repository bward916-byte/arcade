import SwiftUI

// The app's look in one place: desert colors, frosted glass, soft shadows.
enum Theme {
    static let sand = Color(red: 0.96, green: 0.92, blue: 0.84)
    static let rust = Color(red: 0.80, green: 0.36, blue: 0.13)
    static let sage = Color(red: 0.36, green: 0.52, blue: 0.40)
    static let night = Color(red: 0.11, green: 0.12, blue: 0.14)
    static let record = Color(red: 0.90, green: 0.20, blue: 0.18)
    static let parcel = Color(red: 0.93, green: 0.42, blue: 0.0)

    static let corner: CGFloat = 18
}

// Frosted panel with a hairline edge and a soft shadow, used for every floating card.
struct Glass: ViewModifier {
    var corner: CGFloat = Theme.corner
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: corner, style: .continuous).strokeBorder(Color.white.opacity(0.35), lineWidth: 0.8))
            .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
    }
}

extension View {
    func glass(corner: CGFloat = Theme.corner) -> some View { modifier(Glass(corner: corner)) }
}

// The map buttons on the right, stacked in one frosted column like a car's control panel.
struct ControlStack: View {
    let items: [(symbol: String, name: String, action: () -> Void)]
    var body: some View {
        VStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    items[i].action()
                } label: {
                    Image(systemName: items[i].symbol)
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 48, height: 46)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(items[i].name)
                if i < items.count - 1 { Divider().frame(width: 30) }
            }
        }
        .foregroundStyle(.primary)
        .glass(corner: 16)
    }
}

// Shrinks a little while pressed, so taps feel physical.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// The big round record button: a red dot that becomes a rounded square while recording.
struct RecordButton: View {
    let recording: Bool
    let action: () -> Void
    @State private var pulse = false
    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            action()
        } label: {
            ZStack {
                Circle().fill(.white).frame(width: 62, height: 62)
                    .shadow(color: .black.opacity(0.25), radius: 6, y: 3)
                Circle().strokeBorder(Theme.record.opacity(0.25), lineWidth: 3).frame(width: 62, height: 62)
                RoundedRectangle(cornerRadius: recording ? 6 : 22, style: .continuous)
                    .fill(Theme.record)
                    .frame(width: recording ? 24 : 44, height: recording ? 24 : 44)
                if !recording {
                    Circle().stroke(Theme.record.opacity(0.35), lineWidth: 2)
                        .frame(width: 62, height: 62)
                        .scaleEffect(pulse ? 1.25 : 1)
                        .opacity(pulse ? 0 : 1)
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: recording)
        }
        .buttonStyle(PressStyle())
        .onAppear { withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true } }
        .accessibilityLabel(recording ? "Stop recording" : "Record a track")
    }
}

// A real button: solid color, white words. Used for every action that is not a map control.
struct Filled: ButtonStyle {
    var color: Color = Theme.rust
    var wide = false
    var small = false     // for three buttons side by side in a narrow row
    func makeBody(configuration: Configuration) -> some View { Face(label: configuration.label, pressed: configuration.isPressed, color: color, wide: wide, small: small) }
    private struct Face<L: View>: View {
        let label: L
        let pressed: Bool
        let color: Color
        let wide: Bool
        let small: Bool
        @Environment(\.isEnabled) private var enabled
        var body: some View {
            label.font((small ? Font.footnote : Font.subheadline).weight(.semibold)).foregroundStyle(.white)
                .lineLimit(1).fixedSize(horizontal: !wide, vertical: false)
                .frame(maxWidth: wide ? .infinity : nil)
                .padding(.horizontal, small ? 9 : 14).padding(.vertical, wide ? 11 : 7)
                .background(enabled ? color : Color.gray, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .opacity(pressed ? 0.7 : 1)
        }
    }
}
