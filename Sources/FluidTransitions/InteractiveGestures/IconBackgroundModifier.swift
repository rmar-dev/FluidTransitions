import SwiftUI

// MARK: - Icon Background Modifier

/// View modifier that adds background styling to gesture icons
struct IconBackgroundModifier: ViewModifier {
    let showBackground: Bool
    let backgroundColor: Color?
    let frameSize: CGFloat
    let shadowRadius: CGFloat?
    
    func body(content: Content) -> some View {
        if showBackground {
            if let backgroundColor = backgroundColor {
                // Custom background color
                content
                    .background(
                        Circle()
                            .fill(backgroundColor.gradient)
                    )
                    .clipShape(Circle())
                    .shadow(radius: shadowRadius ?? 0)
            } else {
                // Default material background
                content
                    .background(
                        ZStack {
                            Circle().fill(Color.black.opacity(GestureConstants.standardDimmingOpacity))
                            Circle().fill(.ultraThinMaterial)
                            Circle().stroke(.white.opacity(0.6), lineWidth: 2)
                        }
                    )
                    .shadow(
                        color: .black.opacity(GestureConstants.defaultBackgroundOpacity),
                        radius: GestureConstants.extendedShadowRadius,
                        x: 0,
                        y: 5
                    )
            }
        } else {
            content
        }
    }
}


