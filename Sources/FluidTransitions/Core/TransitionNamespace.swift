import SwiftUI

/// A property wrapper that creates and manages a SwiftUI Namespace for transitions.
///
/// `TransitionNamespace` wraps SwiftUI's `@Namespace` to provide a type-safe way to
/// coordinate matched geometry effects across views.
///
/// Example:
/// ```swift
/// struct ContentView: View {
///     @TransitionNamespace var namespace
///
///     var body: some View {
///         CardView()
///             .matchedTransition(id: .card, in: namespace)
///     }
/// }
/// ```
///
/// You can also inject a namespace via the environment:
/// ```swift
/// ParentView()
///     .transitionNamespace(namespace)
///
/// // In child view:
/// @Environment(\.transitionNamespace) var namespace
/// ```
@propertyWrapper
public struct TransitionNamespace: DynamicProperty {
    
    // MARK: - Properties
    
    @Namespace private var namespace
    
    /// The wrapped namespace value.
    public var wrappedValue: Namespace.ID {
        namespace
    }
    
    // MARK: - Initialization
    
    /// Creates a new transition namespace.
    public init() {
        // @Namespace is automatically initialized
    }
}

// MARK: - Environment Support

/// Environment key for injecting a transition namespace.
private struct TransitionNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    /// The current transition namespace from the environment.
    ///
    /// Use this to access a namespace that was injected via `.transitionNamespace(_:)`.
    public var transitionNamespace: Namespace.ID? {
        get { self[TransitionNamespaceKey.self] }
        set { self[TransitionNamespaceKey.self] = newValue }
    }
}

extension View {
    /// Injects a transition namespace into the environment.
    ///
    /// Child views can access the namespace via `@Environment(\.transitionNamespace)`.
    ///
    /// Example:
    /// ```swift
    /// struct ParentView: View {
    ///     @TransitionNamespace var namespace
    ///
    ///     var body: some View {
    ///         ChildView()
    ///             .transitionNamespace(namespace)
    ///     }
    /// }
    ///
    /// struct ChildView: View {
    ///     @Environment(\.transitionNamespace) var namespace
    ///
    ///     var body: some View {
    ///         if let namespace {
    ///             CardView()
    ///                 .matchedTransition(id: .card, in: namespace)
    ///         }
    ///     }
    /// }
    /// ```
    ///
    /// - Parameter namespace: The namespace to inject
    /// - Returns: A view with the namespace in its environment
    public func transitionNamespace(_ namespace: Namespace.ID) -> some View {
        environment(\.transitionNamespace, namespace)
    }
}

