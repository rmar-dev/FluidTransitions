import SwiftUI

// MARK: - TransitionModifier Protocol

/// A protocol for types that can modify transition behavior.
///
/// Conform to this protocol to create custom transition modifiers that can be
/// applied to views during matched geometry transitions.
///
/// Example:
/// ```swift
/// struct ScaleTransitionModifier: TransitionModifier {
///     func body(content: Content, state: TransitionState) -> some View {
///         content
///             .scaleEffect(1.0 + (state.progress * 0.2))
///     }
/// }
/// ```
@available(iOS 17.0, macOS 14.0, *)
public protocol TransitionModifier {
    associatedtype Body: View
    associatedtype Content: View
    
    /// Modifies the content based on the transition state.
    ///
    /// - Parameters:
    ///   - content: The view content to modify
    ///   - state: The current transition state
    /// - Returns: The modified view
    @ViewBuilder
    func body(content: Content, state: TransitionState) -> Body
}

// MARK: - AnimationStyle Protocol

/// A protocol for defining custom animation styles.
///
/// Conform to this protocol to create reusable animation configurations
/// that can be applied to transitions.
///
/// Example:
/// ```swift
/// struct BounceAnimationStyle: AnimationStyle {
///     var animation: Animation {
///         .spring(response: 0.6, dampingFraction: 0.7)
///     }
///
///     var timing: AnimationTiming {
///         AnimationTiming(duration: 0.6, delay: 0.0)
///     }
/// }
/// ```
public protocol AnimationStyle {
    /// The SwiftUI animation to use.
    var animation: Animation { get }
    
    /// The timing configuration for the animation.
    var timing: AnimationTiming { get }
    
    /// Optional easing curve override.
    var easing: AnimationEasing? { get }
}

extension AnimationStyle {
    /// Default easing is nil (uses animation's built-in easing).
    public var easing: AnimationEasing? { nil }
}

/// Timing configuration for animations.
public struct AnimationTiming: Sendable {
    /// The duration of the animation in seconds.
    public let duration: TimeInterval
    
    /// The delay before the animation starts in seconds.
    public let delay: TimeInterval
    
    /// Creates a new animation timing configuration.
    ///
    /// - Parameters:
    ///   - duration: The animation duration
    ///   - delay: The delay before starting (default: 0.0)
    public init(duration: TimeInterval, delay: TimeInterval = 0.0) {
        self.duration = duration
        self.delay = delay
    }
}

/// Easing curve for animations.
public enum AnimationEasing: Sendable {
    case linear
    case easeIn
    case easeOut
    case easeInOut
    case custom(c0x: Double, c0y: Double, c1x: Double, c1y: Double)
    
    /// Converts the easing to a SwiftUI Animation.
    public var animation: Animation {
        switch self {
        case .linear:
            return .linear
        case .easeIn:
            return .easeIn
        case .easeOut:
            return .easeOut
        case .easeInOut:
            return .easeInOut
        case .custom(let c0x, let c0y, let c1x, let c1y):
            return .timingCurve(c0x, c0y, c1x, c1y)
        }
    }
}

// MARK: - GestureHandler Protocol

/// A protocol for handling interactive gestures during transitions.
///
/// Conform to this protocol to create custom gesture handlers that can
/// drive interactive transitions.
///
/// Example:
/// ```swift
/// struct DragGestureHandler: GestureHandler {
///     func handleGesture(
///         value: DragGesture.Value,
///         state: TransitionState
///     ) {
///         let progress = value.translation.height / 300.0
///         state.update(progress: progress)
///     }
///
///     func gestureEnded(
///         value: DragGesture.Value,
///         state: TransitionState
///     ) {
///         if state.progress > 0.5 {
///             state.complete()
///         } else {
///             state.cancel()
///         }
///     }
/// }
/// ```
@available(iOS 17.0, macOS 14.0, *)
public protocol GestureHandler {
    associatedtype GestureValue
    
    /// Handles gesture updates during interaction.
    ///
    /// - Parameters:
    ///   - value: The current gesture value
    ///   - state: The transition state to update
    func handleGesture(value: GestureValue, state: TransitionState)
    
    /// Called when the gesture ends.
    ///
    /// - Parameters:
    ///   - value: The final gesture value
    ///   - state: The transition state to finalize
    func gestureEnded(value: GestureValue, state: TransitionState)
}

// MARK: - FluidTransitionProperties OptionSet

/// An option set representing which properties should animate during a transition.
///
/// Use this to specify which visual properties should be included in a matched transition.
///
/// Example:
/// ```swift
/// let properties: FluidTransitionProperties = [.frame, .position]
/// let allProperties: FluidTransitionProperties = .default
/// ```
public struct FluidTransitionProperties: OptionSet, Sendable {
    public let rawValue: Int
    
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }
    
    /// Animate the frame (size and position together).
    public static let frame = FluidTransitionProperties(rawValue: 1 << 0)
    
    /// Animate the position.
    public static let position = FluidTransitionProperties(rawValue: 1 << 1)
    
    /// Animate the size.
    public static let size = FluidTransitionProperties(rawValue: 1 << 2)
    
    /// Animate the opacity.
    public static let opacity = FluidTransitionProperties(rawValue: 1 << 3)
    
    /// Animate the corner radius.
    public static let cornerRadius = FluidTransitionProperties(rawValue: 1 << 4)
    
    /// Animate the scale.
    public static let scale = FluidTransitionProperties(rawValue: 1 << 5)
    
    /// Animate the rotation.
    public static let rotation = FluidTransitionProperties(rawValue: 1 << 6)
    
    /// Animate the offset.
    public static let offset = FluidTransitionProperties(rawValue: 1 << 7)
    
    /// Default set of properties (frame + opacity).
    public static let `default`: FluidTransitionProperties = [.frame, .opacity]
    
    /// All available properties.
    public static let all: FluidTransitionProperties = [
        .frame, .position, .size, .opacity,
        .cornerRadius, .scale, .rotation, .offset
    ]
}

// MARK: - ExpansionMode

/// Defines how a view expands during a transition.
///
/// Use this to control whether an expanding view pushes other content around
/// or overlays on top of the existing content.
///
/// Example:
/// ```swift
/// .matchedTransition(id: .card, in: namespace, expansionMode: .overlay)
/// ```
public enum ExpansionMode: Sendable {
    /// The view expands within the layout, pushing other content around.
    ///
    /// This is the default mode where the view is part of the layout hierarchy
    /// and its size changes affect the surrounding views.
    case pushContent
    
    /// The view expands as an overlay on top of other content.
    ///
    /// In this mode, the view is rendered in a ZStack overlay and doesn't
    /// affect the layout of surrounding views. Often combined with a dimmed
    /// background for focus.
    case overlay
}

// MARK: - ExpansionTarget

/// Defines the target size for view expansion.
///
/// Use this to control whether an expanding view fills the view container or entire screen.
///
/// Example:
/// ```swift
/// .expansionContainer(mode: .overlay, target: .fullScreen)
/// ```
public enum ExpansionTarget: Sendable, Equatable {
    /// Expand to a custom size.
    case custom(CGSize)
    
    /// Expand to a flexible size with optional width/height.
    /// When width or height is nil, that dimension uses the parent superview's size.
    /// - Parameters:
    ///   - width: Optional width (nil = use parent superview width)
    ///   - height: Optional height (nil = use parent superview height)
    case flexible(width: CGFloat?, height: CGFloat?)
    
    /// Expand to fill the available container view (respects safe area).
    /// This is the most common option - fills the view hierarchy where the view is placed.
    case fullView
    
    /// Expand to fill the entire screen (ignores safe area and container).
    /// Uses UIScreen bounds to fill the complete screen edge-to-edge.
    case fullScreen
    
    public static func == (lhs: ExpansionTarget, rhs: ExpansionTarget) -> Bool {
        switch (lhs, rhs) {
        case (.fullView, .fullView):
            return true
        case (.fullScreen, .fullScreen):
            return true
        case (.custom(let lhsSize), .custom(let rhsSize)):
            return lhsSize == rhsSize
        case (.flexible(let lhsWidth, let lhsHeight), .flexible(let rhsWidth, let rhsHeight)):
            return lhsWidth == rhsWidth && lhsHeight == rhsHeight
        default:
            return false
        }
    }
    
    /// Returns a human-readable display name for the expansion target.
    ///
    /// Useful for UI labels, debugging, and settings interfaces.
    ///
    /// Example:
    /// ```swift
    /// Text(expansionTarget?.displayName ?? "Natural Size")
    /// // Shows: "Full View", "Full Screen", or "Custom 400×600"
    /// ```
    public var displayName: String {
        switch self {
        case .custom(let size):
            return "Custom \(Int(size.width))×\(Int(size.height))"
        case .flexible(let width, let height):
            let widthStr = width.map { "\(Int($0))" } ?? "Auto"
            let heightStr = height.map { "\(Int($0))" } ?? "Auto"
            return "Flexible \(widthStr)×\(heightStr)"
        case .fullView:
            return "Full View"
        case .fullScreen:
            return "Full Screen"
        }
    }
}

// MARK: - TransitionConfiguration

/// Configuration for customizing transition behavior.
///
/// Use this to configure how transitions should behave, including
/// animation properties, interaction settings, and visual properties.
///
/// Example:
/// ```swift
/// let config = TransitionConfiguration(
///     properties: [.frame, .opacity],
///     duration: 0.4,
///     expansionMode: .overlay,
///     allowsInteraction: true
/// )
/// ```
public struct TransitionConfiguration {
    /// The properties that should animate during the transition.
    public let properties: FluidTransitionProperties
    
    /// The duration of the transition in seconds.
    public let duration: TimeInterval
    
    /// The delay before the transition starts in seconds.
    public let delay: TimeInterval
    
    /// Whether the transition allows interactive gestures.
    public let allowsInteraction: Bool
    
    /// The animation curve to use.
    public let animation: Animation
    
    /// Whether to use matched geometry effect.
    public let useMatchedGeometry: Bool
    
    /// The anchor point for transformations (0.0 to 1.0 in each axis).
    public let anchorPoint: UnitPoint
    
    /// The expansion mode for the transition.
    public let expansionMode: ExpansionMode?
    
    /// The target size for expansion.
    public let expansionTarget: ExpansionTarget?
    
    /// The alignment configuration for content.
    public let alignment: TransitionAlignment?
    
    /// Custom metadata for the configuration.
    public let metadata: [String: Any]
    
    /// Creates a new transition configuration.
    ///
    /// - Parameters:
    ///   - properties: The properties to animate (default: `.default`)
    ///   - duration: The transition duration (default: 0.3)
    ///   - delay: The delay before starting (default: 0.0)
    ///   - allowsInteraction: Whether interaction is allowed (default: false)
    ///   - animation: The animation to use (default: `.spring()`)
    ///   - useMatchedGeometry: Whether to use matched geometry (default: true)
    ///   - anchorPoint: The anchor point for transforms (default: `.center`)
    ///   - expansionMode: The expansion mode (default: nil)
    ///   - expansionTarget: The target size for expansion (default: nil)
    ///   - alignment: The alignment configuration (default: nil)
    ///   - metadata: Custom metadata dictionary (default: empty)
    public init(
        properties: FluidTransitionProperties = .default,
        duration: TimeInterval = 0.3,
        delay: TimeInterval = 0.0,
        allowsInteraction: Bool = false,
        animation: Animation = .spring(),
        useMatchedGeometry: Bool = true,
        anchorPoint: UnitPoint = .center,
        expansionMode: ExpansionMode? = nil,
        expansionTarget: ExpansionTarget? = nil,
        alignment: TransitionAlignment? = nil,
        metadata: [String: Any] = [:]
    ) {
        self.properties = properties
        self.duration = duration
        self.delay = delay
        self.allowsInteraction = allowsInteraction
        self.animation = animation
        self.useMatchedGeometry = useMatchedGeometry
        self.anchorPoint = anchorPoint
        self.expansionMode = expansionMode
        self.expansionTarget = expansionTarget
        self.alignment = alignment
        self.metadata = metadata
    }
}

// MARK: - Default Implementations

extension TransitionConfiguration {
    /// A configuration with default spring animation.
    public static let spring = TransitionConfiguration(
        animation: .spring(response: 0.5, dampingFraction: 0.8)
    )
    
    /// A configuration with linear animation.
    public static let linear = TransitionConfiguration(
        animation: .linear(duration: 0.3)
    )
    
    /// A configuration with ease-in-out animation.
    public static let easeInOut = TransitionConfiguration(
        animation: .easeInOut(duration: 0.3)
    )
    
    /// A configuration for quick transitions.
    public static let quick = TransitionConfiguration(
        duration: 0.2,
        animation: .spring(response: 0.3, dampingFraction: 0.9)
    )
    
    /// A configuration for slow, dramatic transitions.
    public static let dramatic = TransitionConfiguration(
        duration: 0.6,
        animation: .spring(response: 0.6, dampingFraction: 0.7)
    )
    
    /// A configuration for interactive transitions.
    public static let interactive = TransitionConfiguration(
        allowsInteraction: true,
        animation: .interactiveSpring()
    )
    
    /// A configuration for overlay expansions filling the container view.
    public static let overlayFullView = TransitionConfiguration(
        duration: 0.5,
        animation: .spring(response: 0.6, dampingFraction: 0.8),
        expansionMode: .overlay,
        expansionTarget: .fullView
    )
    
    /// A configuration for overlay expansions with full screen target.
    public static let overlayFullScreen = TransitionConfiguration(
        duration: 0.5,
        animation: .spring(response: 0.6, dampingFraction: 0.8),
        expansionMode: .overlay,
        expansionTarget: .fullScreen
    )
    
    /// A configuration for push content expansions.
    public static let pushContent = TransitionConfiguration(
        duration: 0.4,
        animation: .spring(response: 0.5, dampingFraction: 0.8),
        expansionMode: .pushContent
    )
}

