import SwiftUI

/// FluidTransitions - A modern, type-safe animation framework for SwiftUI
///
/// FluidTransitions extends SwiftUI's matched geometry effect with a declarative,
/// composable API that makes building fluid, interactive transitions effortless.
///
/// ## Overview
///
/// FluidTransitions provides three core building blocks:
///
/// - ``TransitionID``: Type-safe identifiers for matched views
/// - ``TransitionNamespace``: Property wrapper for managing transition namespaces
/// - ``TransitionState``: Observable state for tracking transition progress
///
/// ## Getting Started
///
/// Basic card transition:
///
/// ```swift
/// struct ContentView: View {
///     @TransitionNamespace var namespace
///     @State private var isExpanded = false
///
///     var body: some View {
///         ZStack {
///             if !isExpanded {
///                 CardView()
///                     .matchedGeometryEffect(id: TransitionID.card, in: namespace)
///                     .onTapGesture { isExpanded = true }
///             } else {
///                 ExpandedCardView()
///                     .matchedGeometryEffect(id: TransitionID.card, in: namespace)
///                     .onTapGesture { isExpanded = false }
///             }
///         }
///         .animation(.spring(), value: isExpanded)
///     }
/// }
/// ```
///
/// ## Topics
///
/// ### Core Types
///
/// - ``TransitionID``
/// - ``TransitionNamespace``
/// - ``TransitionState``
///
/// ### Protocols
///
/// - ``TransitionModifier``
/// - ``AnimationStyle``
/// - ``GestureHandler``
///
/// ### Configuration
///
/// - ``TransitionConfiguration``
/// - ``TransitionProperties``
/// - ``AnimationTiming``
/// - ``AnimationEasing``
///
public enum FluidTransitions {
    /// The current version of FluidTransitions.
    public static let version = "0.2.0-sprint2"
    
    /// The build number.
    public static let build = 1
    
    /// Full version string.
    public static var versionString: String {
        "\(version) (build \(build))"
    }
}

// Note: All public types are automatically exported by the module
