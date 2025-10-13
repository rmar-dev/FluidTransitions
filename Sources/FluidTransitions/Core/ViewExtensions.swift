import SwiftUI

// MARK: - View Extensions

extension View {
    /// Conditionally applies a transformation to the view.
    ///
    /// This helper makes it easier to conditionally apply view modifiers based on a boolean condition.
    /// Instead of wrapping views in if-else statements, you can chain this modifier directly.
    ///
    /// Example:
    /// ```swift
    /// CardView()
    ///     .if(showDebug) { view in
    ///         view.debugTransitions(color: .green)
    ///     }
    ///     .if(isHighlighted) { view in
    ///         view.overlay(
    ///             RoundedRectangle(cornerRadius: 12)
    ///                 .stroke(Color.blue, lineWidth: 2)
    ///         )
    ///     }
    /// ```
    ///
    /// - Parameters:
    ///   - condition: Boolean condition to check
    ///   - transform: Transformation to apply if condition is true
    /// - Returns: The original view if condition is false, otherwise the transformed view
    @ViewBuilder
    public func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}


