import SwiftUI

/// Three bouncing dots in an assistant bubble, shown while a reply is on its way.
struct TypingIndicator: View {
    @Environment(\.themePalette) private var theme

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(theme.brand)
                        .frame(width: 8, height: 8)
                        .phaseAnimator([0.0, -6.0]) { dot, offset in
                            dot.offset(y: offset)
                        } animation: { _ in
                            .easeInOut(duration: 0.4).delay(Double(index) * 0.12)
                        }
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .appGlass(in: MessageBubble.shape(isUser: false))

            Spacer()
        }
        .transition(.scale(scale: 0.85, anchor: .bottomLeading).combined(with: .opacity))
        .accessibilityElement()
        .accessibilityLabel("The assistant is writing")
    }
}

#Preview {
    ZStack {
        AppBackground()
        TypingIndicator()
            .padding()
    }
}
