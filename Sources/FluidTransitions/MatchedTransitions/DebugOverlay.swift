import SwiftUI

// MARK: - Debug Overlay Extension

extension View {
    /// Enables debug visualization for matched transitions.
    ///
    /// Shows visual overlays to help debug transition issues, including:
    /// - Boundary rectangles to see the matched geometry bounds
    /// - Transition ID labels to identify which views are matched
    /// - Color coding to distinguish between different transition elements
    ///
    /// This modifier is PURELY DECORATIVE and does not affect view layout or size.
    /// It only adds visual overlays with `.allowsHitTesting(false)`.
    ///
    /// Example:
    /// ```swift
    /// CardView()
    ///     .matchedTransition(id: .card, in: namespace)
    ///     .debugTransitions()  // Shows debug overlay
    /// ```
    ///
    /// Advanced usage:
    /// ```swift
    /// CardView()
    ///     .matchedTransition(id: .card, in: namespace)
    ///     .debugTransitions(
    ///         label: "Card",
    ///         labelPosition: .topLeading,
    ///         color: .green,
    ///         lineWidth: 2
    ///     )
    /// ```
    ///
    /// - Parameters:
    ///   - label: Optional label text (default: "Debug")
    ///   - labelPosition: Where to position the label (default: .topLeading)
    ///   - showBounds: Whether to show boundary rectangles (default: true)
    ///   - showAnchor: Whether to show anchor point (default: false)
    ///   - color: The color for debug overlays (default: .red)
    ///   - lineWidth: The width of the border line (default: 2)
    /// - Returns: A view with debug visualization overlays
    public func debugTransitions(
        label: String = "Debug",
        labelPosition: Alignment = .topLeading,
        showBounds: Bool = true,
        showAnchor: Bool = false,
        color: Color = .red,
        lineWidth: CGFloat = 2
    ) -> some View {
        self.modifier(
            DebugTransitionModifier(
                label: label,
                labelPosition: labelPosition,
                showBounds: showBounds,
                showAnchor: showAnchor,
                color: color,
                lineWidth: lineWidth
            )
        )
    }
}

// MARK: - Debug Transition Modifier

/// A view modifier that adds debug visualization for transitions.
/// This modifier is PURELY DECORATIVE and does not affect layout.
struct DebugTransitionModifier: ViewModifier {
    let label: String
    let labelPosition: Alignment
    let showBounds: Bool
    let showAnchor: Bool
    let color: Color
    let lineWidth: CGFloat
    
    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { geometry in
                    ZStack {
                        // Show boundary rectangle
                        if showBounds {
                            Rectangle()
                                .stroke(color, lineWidth: lineWidth)
                                .allowsHitTesting(false)
                        }
                        
                        // Show anchor point
                        if showAnchor {
                            Circle()
                                .fill(color)
                                .frame(width: 8, height: 8)
                                .position(
                                    x: geometry.size.width / 2,
                                    y: geometry.size.height / 2
                                )
                                .allowsHitTesting(false)
                        }
                        
                        // Show label and size at specified position
                        VStack(spacing: 2) {
                            Text("🔍 \(label)")
                                .font(.system(size: 10, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(color.opacity(0.9))
                                .foregroundStyle(.white)
                                .cornerRadius(4)
                            
                            Text(String(format: "%.0f×%.0f", geometry.size.width, geometry.size.height))
                                .font(.system(size: 9, weight: .medium))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(color.opacity(0.7))
                                .foregroundStyle(.white)
                                .cornerRadius(3)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: labelPosition)
                        .padding(4)
                        .allowsHitTesting(false)
                    }
                    .zIndex(999999)
                }
            }
    }
}

// MARK: - Debug Container Bounds

extension View {
    /// Shows a debug overlay for container bounds.
    ///
    /// Apply this to the view that has `.expansionContainerView()` to visualize
    /// the container's actual bounds with a colored rectangle.
    ///
    /// Example:
    /// ```swift
    /// VStack {
    ///     CardView()
    /// }
    /// .frame(width: 300, height: 300)
    /// .expansionContainerView()
    /// .debugContainerBounds(color: .red, label: "Container")
    /// ```
    ///
    /// - Parameters:
    ///   - color: The color for the debug border (default: .red)
    ///   - label: The label text prefix (default: "Container")
    ///   - labelPosition: The alignment for the label (default: .topLeading)
    ///   - lineWidth: The width of the border line (default: 3)
    /// - Returns: A view with a debug overlay showing container bounds
    public func debugContainerBounds(
        color: Color = .red,
        label: String = "Container",
        labelPosition: Alignment = .topLeading,
        lineWidth: CGFloat = 3
    ) -> some View {
        self.overlay {
            GeometryReader { geometry in
                Rectangle()
                    .stroke(color, lineWidth: lineWidth)
                    .allowsHitTesting(false)
                    .overlay(alignment: labelPosition) {
                        Text(String(format: "%@: %.0f×%.0f", label, geometry.size.width, geometry.size.height))
                            .font(.system(size: 9, weight: .medium))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(color.opacity(0.9))
                            .foregroundStyle(.white)
                            .cornerRadius(3)
                            .padding(4)
                            .allowsHitTesting(false)
                    }
            }
        }
    }
}

// MARK: - Preference Key for Parent Size

private struct ParentSizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

// MARK: - Debug Transition with ID

extension View {
    /// Enables debug visualization with a specific transition ID displayed.
    ///
    /// This variant shows the actual transition ID in the debug overlay,
    /// making it easier to identify which views are matched together.
    ///
    /// This modifier is PURELY DECORATIVE and does not affect view layout.
    ///
    /// Example:
    /// ```swift
    /// CardView()
    ///     .matchedTransition(id: .card, in: namespace)
    ///     .debugTransition(id: .card, color: .blue)
    /// ```
    ///
    /// - Parameters:
    ///   - id: The transition ID to display
    ///   - labelPosition: Where to position the label (default: .topLeading)
    ///   - showBounds: Whether to show boundary rectangles (default: true)
    ///   - showAnchor: Whether to show anchor point (default: false)
    ///   - color: The color for debug overlays (default: .red)
    ///   - lineWidth: The width of the border line (default: 2)
    /// - Returns: A view with debug visualization showing the transition ID
    public func debugTransition(
        id: TransitionID,
        labelPosition: Alignment = .topLeading,
        showBounds: Bool = true,
        showAnchor: Bool = false,
        color: Color = .red,
        lineWidth: CGFloat = 2
    ) -> some View {
        self.debugTransitions(
            label: id.description,
            labelPosition: labelPosition,
            showBounds: showBounds,
            showAnchor: showAnchor,
            color: color,
            lineWidth: lineWidth
        )
    }
}


