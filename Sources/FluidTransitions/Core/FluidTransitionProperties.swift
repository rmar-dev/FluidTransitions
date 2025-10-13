import Foundation

// MARK: - Fluid Transition Properties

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


