import SwiftUI

// MARK: - Automatic Back Navigation

public extension View {
    /// Replaces native navigation with FluidTransitions interactive edge gestures.
    ///
    /// This modifier:
    /// - Hides the native back button
    /// - Adds swipe-from-left-edge gesture for back navigation
    /// - Uses the same feel as iOS native navigation
    ///
    /// Example:
    /// ```swift
    /// NavigationStack {
    ///     DetailView()
    ///         .automaticBackNavigation()
    /// }
    /// ```
    ///
    /// - Parameter enabled: Whether to enable the automatic back navigation. Default is `true`.
    /// - Parameter hideBackButton: Whether to hide the native back button. Default is `true`.
    func automaticBackNavigation(
        enabled: Bool = true,
        hideBackButton: Bool = true
    ) -> some View {
        self.modifier(
            AutomaticBackNavigationModifier(
                enabled: enabled,
                hideBackButton: hideBackButton
            )
        )
    }
}

public struct AutomaticBackNavigationModifier: ViewModifier {
    let enabled: Bool
    let hideBackButton: Bool
    
    @Environment(\.dismiss) private var dismiss
    
    public func body(content: Content) -> some View {
        if enabled {
            content
                .navigationBarBackButtonHidden(hideBackButton)
                .interactiveEdgeGestures(actions: [
                    .nativeBackNavigation {
                        Task { @MainActor in
                            dismiss()
                        }
                    }
                ])
        } else {
            content
        }
    }
}

// MARK: - Macro-like Convenience

public extension View {
    /// Alternative syntax: marks a view as using FluidTransitions navigation.
    ///
    /// Equivalent to `.automaticBackNavigation()` but more declarative.
    ///
    /// Example:
    /// ```swift
    /// struct DetailView: View {
    ///     var body: some View {
    ///         content
    ///             .fluidNavigable()
    ///     }
    /// }
    /// ```
    func fluidNavigable(
        enabled: Bool = true,
        hideBackButton: Bool = true
    ) -> some View {
        self.automaticBackNavigation(
            enabled: enabled,
            hideBackButton: hideBackButton
        )
    }
}

