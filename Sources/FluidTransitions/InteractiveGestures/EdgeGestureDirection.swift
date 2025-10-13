import Foundation

// MARK: - Edge Gesture Direction

/// Defines the direction of an edge gesture
public enum EdgeGestureDirection: Sendable, CaseIterable {
    case topDown      // Swipe from top edge downward
    case bottomUp     // Swipe from bottom edge upward
    case leftToRight  // Swipe from left edge to right
    case rightToLeft  // Swipe from right edge to left
    
    /// Returns true if this is a horizontal gesture
    public var isHorizontal: Bool {
        self == .leftToRight || self == .rightToLeft
    }
    
    /// Returns true if this is a vertical gesture
    public var isVertical: Bool {
        self == .topDown || self == .bottomUp
    }
}


