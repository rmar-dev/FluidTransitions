import CoreGraphics
import SwiftUI

// MARK: - Expansion Target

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
    
    /// Returns the preferred animation for this expansion target.
    ///
    /// Each target has a tuned animation that feels natural for its expansion type:
    /// - `.fullScreen`: Smooth and confident (0.5s response, 0.8 damping)
    /// - `.fullView`: Quick and responsive (0.4s response, 0.9 damping)
    /// - `.custom`: Balanced (0.45s response, 0.85 damping)
    /// - `.flexible`: Adaptive (0.4s response, 0.88 damping)
    ///
    /// Example:
    /// ```swift
    /// withAnimation(target.preferredAnimation) {
    ///     isExpanded.toggle()
    /// }
    /// ```
    public var preferredAnimation: Animation {
        switch self {
        case .fullScreen:
            return AnimationConstants.fullScreenExpansion
        case .fullView:
            return AnimationConstants.fullViewExpansion
        case .custom:
            return AnimationConstants.customExpansion
        case .flexible:
            return AnimationConstants.flexibleExpansion
        }
    }
}


