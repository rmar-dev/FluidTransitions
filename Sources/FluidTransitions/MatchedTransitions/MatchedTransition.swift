import SwiftUI

// MARK: - MatchedTransition View Extension

extension View {
    /// Applies a matched geometry effect to this view.
    ///
    /// Simplifies SwiftUI's matchedGeometryEffect with a cleaner API that integrates
    /// with FluidTransitions' type-safe identifiers and property system.
    ///
    /// Example:
    /// ```swift
    /// struct MyView: View {
    ///     @TransitionNamespace var namespace
    ///     @State private var isExpanded = false
    ///
    ///     var body: some View {
    ///         CardView()
    ///             .matchedTransition(id: .card, in: namespace)
    ///             .onTapGesture {
    ///                 withAnimation(.spring()) {
    ///                     isExpanded.toggle()
    ///                 }
    ///             }
    ///     }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this transition
    ///   - namespace: The namespace for matched views
    ///   - properties: Properties to match (default: .frame)
    ///   - anchor: Anchor point for the transition (default: .center)
    ///   - isSource: Whether this view is the source (default: true)
    /// - Returns: A view with matched geometry effect applied
    public func matchedTransition(
        id: TransitionID,
        in namespace: Namespace.ID,
        properties: FluidTransitionProperties = .frame,
        anchor: UnitPoint = .center,
        isSource: Bool = true
    ) -> some View {
        self.modifier(
            MatchedTransitionModifier(
                id: id,
                namespace: namespace,
                properties: properties,
                anchor: anchor,
                isSource: isSource
            )
        )
    }
    
    /// Applies matched transition using namespace from environment.
    ///
    /// Uses the namespace injected via `.transitionNamespace()`. This is useful
    /// for child views that don't want to explicitly pass the namespace around.
    ///
    /// Example:
    /// ```swift
    /// // Parent provides namespace
    /// struct ParentView: View {
    ///     @TransitionNamespace var namespace
    ///
    ///     var body: some View {
    ///         ChildView()
    ///             .transitionNamespace(namespace)
    ///     }
    /// }
    ///
    /// // Child uses from environment
    /// struct ChildView: View {
    ///     var body: some View {
    ///         Text("Hello")
    ///             .matchedTransition(id: .greeting)  // No namespace parameter!
    ///     }
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - id: Unique identifier for this transition
    ///   - properties: Properties to match (default: .frame)
    ///   - anchor: Anchor point for the transition (default: .center)
    ///   - isSource: Whether this view is the source (default: true)
    /// - Returns: A view with matched geometry effect applied if namespace is available
    public func matchedTransition(
        id: TransitionID,
        properties: FluidTransitionProperties = .frame,
        anchor: UnitPoint = .center,
        isSource: Bool = true
    ) -> some View {
        self.modifier(
            MatchedTransitionEnvironmentModifier(
                id: id,
                properties: properties,
                anchor: anchor,
                isSource: isSource
            )
        )
    }
}

// MARK: - Environment-based Modifier

/// A modifier that applies matched transition using namespace from environment.
struct MatchedTransitionEnvironmentModifier: ViewModifier {
    let id: TransitionID
    let properties: FluidTransitionProperties
    let anchor: UnitPoint
    let isSource: Bool
    
    @Environment(\.transitionNamespace) var namespace
    
    func body(content: Content) -> some View {
        if let namespace {
            content
                .matchedTransition(
                    id: id,
                    in: namespace,
                    properties: properties,
                    anchor: anchor,
                    isSource: isSource
                )
        } else {
            #if DEBUG
            content
                .overlay(alignment: .topTrailing) {
                    Text("⚠️")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                        .padding(2)
                        .background(.orange.opacity(0.2))
                        .cornerRadius(2)
                        .help("Transition namespace not found in environment")
                }
            #else
            content
            #endif
        }
    }
}


