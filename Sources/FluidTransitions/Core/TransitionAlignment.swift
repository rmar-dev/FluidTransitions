import SwiftUI

// MARK: - TransitionAlignment

/// Defines alignment positions for source and destination states in a transition.
///
/// Use this to specify where content should be positioned in both the compact (source)
/// and expanded (destination) states of a transition.
///
/// Example:
/// ```swift
/// let alignment = TransitionAlignment(source: .center, destination: .top)
///
/// // Or use presets
/// let alignment = TransitionAlignment.centerToTop
/// ```
public struct TransitionAlignment: Sendable, Equatable {
    /// The alignment in the source (compact) state.
    public let source: Alignment
    
    /// The alignment in the destination (expanded) state.
    public let destination: Alignment
    
    /// Creates a new transition alignment configuration.
    ///
    /// - Parameters:
    ///   - source: The alignment in the source state
    ///   - destination: The alignment in the destination state
    public init(source: Alignment, destination: Alignment) {
        self.source = source
        self.destination = destination
    }
    
    /// Returns the appropriate alignment based on the current state.
    ///
    /// - Parameter isExpanded: Whether the transition is in the expanded state
    /// - Returns: The source alignment if not expanded, otherwise the destination alignment
    public func alignment(for isExpanded: Bool) -> Alignment {
        isExpanded ? destination : source
    }
}

// MARK: - Common Presets

extension TransitionAlignment {
    /// Content stays centered in both states.
    public static let centered = TransitionAlignment(source: .center, destination: .center)
    
    /// Content moves from center to top.
    public static let centerToTop = TransitionAlignment(source: .center, destination: .top)
    
    /// Content moves from center to bottom.
    public static let centerToBottom = TransitionAlignment(source: .center, destination: .bottom)
    
    /// Content moves from center to leading edge.
    public static let centerToLeading = TransitionAlignment(source: .center, destination: .leading)
    
    /// Content moves from center to trailing edge.
    public static let centerToTrailing = TransitionAlignment(source: .center, destination: .trailing)
    
    /// Content moves from leading to center.
    public static let leadingToCenter = TransitionAlignment(source: .leading, destination: .center)
    
    /// Content moves from trailing to center.
    public static let trailingToCenter = TransitionAlignment(source: .trailing, destination: .center)
    
    /// Content moves from top to center.
    public static let topToCenter = TransitionAlignment(source: .top, destination: .center)
    
    /// Content moves from bottom to center.
    public static let bottomToCenter = TransitionAlignment(source: .bottom, destination: .center)
    
    /// Content moves from top-leading corner to center.
    public static let topLeadingToCenter = TransitionAlignment(source: .topLeading, destination: .center)
    
    /// Content moves from top-trailing corner to center.
    public static let topTrailingToCenter = TransitionAlignment(source: .topTrailing, destination: .center)
    
    /// Content moves from bottom-leading corner to center.
    public static let bottomLeadingToCenter = TransitionAlignment(source: .bottomLeading, destination: .center)
    
    /// Content moves from bottom-trailing corner to center.
    public static let bottomTrailingToCenter = TransitionAlignment(source: .bottomTrailing, destination: .center)
}

// MARK: - Alignment Helpers

extension Alignment {
    /// Returns the opposite alignment position.
    ///
    /// Example:
    /// ```swift
    /// Alignment.top.opposite        // .bottom
    /// Alignment.topLeading.opposite // .bottomTrailing
    /// Alignment.center.opposite     // .center
    /// ```
    public var opposite: Alignment {
        switch self {
        case .topLeading:
            return .bottomTrailing
        case .top:
            return .bottom
        case .topTrailing:
            return .bottomLeading
        case .leading:
            return .trailing
        case .center:
            return .center
        case .trailing:
            return .leading
        case .bottomLeading:
            return .topTrailing
        case .bottom:
            return .top
        case .bottomTrailing:
            return .topLeading
        default:
            return .center
        }
    }
    
    /// Whether this alignment is at an edge (not center).
    public var isEdge: Bool {
        self != .center
    }
    
    /// Whether this alignment is at a corner (diagonal).
    public var isCorner: Bool {
        switch self {
        case .topLeading, .topTrailing, .bottomLeading, .bottomTrailing:
            return true
        default:
            return false
        }
    }
    
    /// Whether this alignment is on the top edge.
    public var isTop: Bool {
        switch self {
        case .topLeading, .top, .topTrailing:
            return true
        default:
            return false
        }
    }
    
    /// Whether this alignment is on the bottom edge.
    public var isBottom: Bool {
        switch self {
        case .bottomLeading, .bottom, .bottomTrailing:
            return true
        default:
            return false
        }
    }
    
    /// Whether this alignment is on the leading edge.
    public var isLeading: Bool {
        switch self {
        case .topLeading, .leading, .bottomLeading:
            return true
        default:
            return false
        }
    }
    
    /// Whether this alignment is on the trailing edge.
    public var isTrailing: Bool {
        switch self {
        case .topTrailing, .trailing, .bottomTrailing:
            return true
        default:
            return false
        }
    }
    
    /// Returns the adjacent alignments (up to 3 for corners, 2 for edges).
    ///
    /// Example:
    /// ```swift
    /// Alignment.top.adjacent // [.topLeading, .topTrailing]
    /// Alignment.topLeading.adjacent // [.top, .leading]
    /// ```
    public var adjacent: [Alignment] {
        switch self {
        case .topLeading:
            return [.top, .leading]
        case .top:
            return [.topLeading, .topTrailing]
        case .topTrailing:
            return [.top, .trailing]
        case .leading:
            return [.topLeading, .bottomLeading]
        case .center:
            return [] // Center has no adjacent alignments
        case .trailing:
            return [.topTrailing, .bottomTrailing]
        case .bottomLeading:
            return [.bottom, .leading]
        case .bottom:
            return [.bottomLeading, .bottomTrailing]
        case .bottomTrailing:
            return [.bottom, .trailing]
        default:
            return []
        }
    }
    
    /// Returns padding (insets) appropriate for content positioned at this alignment.
    ///
    /// This helper calculates EdgeInsets that provide spacing away from the alignment edges.
    /// For example, `.topLeading` returns padding on bottom and trailing to push away from that corner.
    ///
    /// Example:
    /// ```swift
    /// let padding = Alignment.topLeading.padding(spacing: 16)
    /// // Returns EdgeInsets(top: 0, leading: 0, bottom: 16, trailing: 16)
    ///
    /// MyView()
    ///     .padding(alignment.padding(spacing: containerSpacing))
    /// ```
    ///
    /// - Parameter spacing: The spacing value to apply on the opposite edges
    /// - Returns: EdgeInsets with spacing on the edges opposite to the alignment position
    public func padding(spacing: CGFloat) -> EdgeInsets {
        switch self {
        case .topLeading:
            return EdgeInsets(top: 0, leading: 0, bottom: spacing, trailing: spacing)
        case .top:
            return EdgeInsets(top: 0, leading: 0, bottom: spacing, trailing: 0)
        case .topTrailing:
            return EdgeInsets(top: 0, leading: spacing, bottom: spacing, trailing: 0)
        case .leading:
            return EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: spacing)
        case .center:
            return EdgeInsets(top: 0, leading: 0, bottom: spacing, trailing: 0)
        case .trailing:
            return EdgeInsets(top: 0, leading: spacing, bottom: 0, trailing: 0)
        case .bottomLeading:
            return EdgeInsets(top: spacing, leading: 0, bottom: 0, trailing: spacing)
        case .bottom:
            return EdgeInsets(top: spacing, leading: 0, bottom: 0, trailing: 0)
        case .bottomTrailing:
            return EdgeInsets(top: spacing, leading: spacing, bottom: 0, trailing: 0)
        default:
            return EdgeInsets(top: 0, leading: 0, bottom: spacing, trailing: 0)
        }
    }
}


