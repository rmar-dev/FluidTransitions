import SwiftUI

// MARK: - ContentVisibility

/// Defines when content should be visible during a transition.
///
/// Use this to control whether content appears only in the source state,
/// only in the destination state, or always.
///
/// Example:
/// ```swift
/// .conditionalContent(
///     visibility: .destinationOnly,
///     isExpanded: $isExpanded
/// ) {
///     DetailView()
/// }
/// ```
public enum ContentVisibility: String, CaseIterable, Identifiable, Sendable {
    /// Content is only visible in the source (compact) state.
    case sourceOnly = "Source Only"
    
    /// Content is only visible in the destination (expanded) state.
    case destinationOnly = "Destination Only"
    
    /// Content is always visible.
    case always = "Always"
    
    /// Content is never visible.
    case never = "Never"
    
    public var id: String { rawValue }
    
    /// Determines if content should be visible based on the current state.
    ///
    /// - Parameter isExpanded: Whether the transition is in the expanded state
    /// - Returns: True if content should be visible
    public func shouldShow(isExpanded: Bool) -> Bool {
        switch self {
        case .sourceOnly:
            return !isExpanded
        case .destinationOnly:
            return isExpanded
        case .always:
            return true
        case .never:
            return false
        }
    }
}

// MARK: - View Extensions

public extension View {
    /// Conditionally shows content based on the transition state.
    ///
    /// This modifier wraps content and shows/hides it based on the visibility
    /// mode and current expansion state.
    ///
    /// - Parameters:
    ///   - visibility: When the content should be visible
    ///   - isExpanded: Binding to the expansion state
    ///   - transition: Optional transition animation (default: opacity)
    /// - Returns: A view that conditionally shows the content
    func conditionalContent(
        visibility: ContentVisibility,
        isExpanded: Bool,
        transition: AnyTransition = .opacity
    ) -> some View {
        self.modifier(
            ConditionalContentModifier(
                visibility: visibility,
                isExpanded: isExpanded,
                transition: transition
            )
        )
    }
}

/// Internal modifier for conditional content visibility.
struct ConditionalContentModifier: ViewModifier {
    let visibility: ContentVisibility
    let isExpanded: Bool
    let transition: AnyTransition
    
    func body(content: Content) -> some View {
        if visibility.shouldShow(isExpanded: isExpanded) {
            content
                .transition(transition)
        }
    }
}

// MARK: - Container Spacing

/// Configuration for spacing around conditional content containers.
///
/// Use this to define spacing between content and its container in different states.
public struct ContainerSpacing: Sendable, Equatable {
    /// Spacing in the source (compact) state.
    public let source: CGFloat
    
    /// Spacing in the destination (expanded) state.
    public let destination: CGFloat
    
    /// Creates a new container spacing configuration.
    ///
    /// - Parameters:
    ///   - source: Spacing in source state
    ///   - destination: Spacing in destination state
    public init(source: CGFloat, destination: CGFloat) {
        self.source = source
        self.destination = destination
    }
    
    /// Creates uniform spacing for both states.
    ///
    /// - Parameter spacing: The spacing value to use in both states
    public init(uniform spacing: CGFloat) {
        self.source = spacing
        self.destination = spacing
    }
    
    /// Returns the appropriate spacing based on the current state.
    ///
    /// - Parameter isExpanded: Whether the transition is in the expanded state
    /// - Returns: The source spacing if not expanded, otherwise the destination spacing
    public func spacing(for isExpanded: Bool) -> CGFloat {
        isExpanded ? destination : source
    }
    
    /// Interpolates between source and destination spacing.
    ///
    /// - Parameter progress: Progress value between 0.0 (source) and 1.0 (destination)
    /// - Returns: Interpolated spacing value
    public func interpolated(progress: Double) -> CGFloat {
        source + (destination - source) * progress
    }
}

// MARK: - Common Presets

extension ContainerSpacing {
    /// Compact spacing (8pt) in both states.
    public static let compact = ContainerSpacing(uniform: 8)
    
    /// Regular spacing (16pt) in both states.
    public static let regular = ContainerSpacing(uniform: 16)
    
    /// Spacious spacing (24pt) in both states.
    public static let spacious = ContainerSpacing(uniform: 24)
    
    /// Expands from compact (8pt) to regular (16pt).
    public static let compactToRegular = ContainerSpacing(source: 8, destination: 16)
    
    /// Expands from regular (16pt) to spacious (24pt).
    public static let regularToSpacious = ContainerSpacing(source: 16, destination: 24)
    
    /// Expands from compact (8pt) to spacious (24pt).
    public static let compactToSpacious = ContainerSpacing(source: 8, destination: 24)
}




