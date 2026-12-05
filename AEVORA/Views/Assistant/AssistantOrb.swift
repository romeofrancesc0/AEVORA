import SwiftUI

/// The assistant's "face" on the empty screen: a softly breathing gradient orb.
struct AssistantOrb: View {
    @Environment(\.themePalette) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // A warm glow behind the orb, slightly off-center.
            Circle()
                .fill(theme.accentGradient)
                .frame(width: 76, height: 76)
                .blur(radius: 28)
                .offset(x: 20, y: 24)
                .opacity(0.75)

            Circle()
                .fill(theme.brandGradient)
                .frame(width: 96, height: 96)
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundStyle(.white)
                        .symbolEffect(.pulse, isActive: !reduceMotion)
                }
                .overlay {
                    Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1)
                }
                .shadow(color: theme.brandSolid.opacity(0.45), radius: 22, y: 10)
        }
        .phaseAnimator(reduceMotion ? [1.0] : [1.0, 1.06]) { orb, scale in
            orb.scaleEffect(scale)
        } animation: { _ in
            .easeInOut(duration: 2.2)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    ZStack {
        AppBackground()
        AssistantOrb()
    }
}
