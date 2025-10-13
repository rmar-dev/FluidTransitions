import CoreGraphics

// MARK: - Edge Gesture Progress

/// Represents the progress of an edge gesture
public struct EdgeGestureProgress: Sendable {
    /// The current progress value (0.0 to 1.0)
    public let progress: CGFloat
    
    /// The direction of the gesture
    public let direction: EdgeGestureDirection
    
    /// The translation in points
    public let translation: CGSize
    
    /// The velocity of the gesture
    public let velocity: CGSize
    
    /// Whether the gesture has reached the activation threshold
    public var isActive: Bool {
        progress >= 1.0
    }
    
    /// Whether the gesture is in progress
    public var isInProgress: Bool {
        progress > 0.0
    }
}


