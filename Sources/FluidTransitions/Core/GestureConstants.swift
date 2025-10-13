import CoreGraphics

// MARK: - Gesture Constants

/// Constants for gesture recognition and interaction
public enum GestureConstants {
    
    // MARK: - Edge Insets
    
    /// Standard edge inset for detecting left/right swipes (in points)
    public static let standardEdgeInset: CGFloat = 50
    
    /// Reduced edge inset for settings/secondary gestures (in points)
    public static let reducedEdgeInset: CGFloat = 40
    
    /// Wide edge inset for primary gestures (in points)
    public static let wideEdgeInset: CGFloat = 60
    
    /// Narrow edge inset for tertiary gestures (in points)
    public static let narrowEdgeInset: CGFloat = 30
    
    // MARK: - Activation Thresholds
    
    /// Standard distance threshold for activating a gesture (in points)
    public static let standardActivationThreshold: CGFloat = 80
    
    /// Extended distance threshold for larger gestures (in points)
    public static let extendedActivationThreshold: CGFloat = 100
    
    /// Long distance threshold for full-screen gestures (in points)
    public static let longActivationThreshold: CGFloat = 150
    
    // MARK: - Gesture Detection
    
    /// Minimum distance before a gesture is recognized (in points)
    public static let minimumGestureDistance: CGFloat = 10
    
    /// Velocity threshold for quick gesture completion (in points per second)
    public static let velocityThreshold: CGFloat = 500
    
    /// Maximum offset for gesture indicators (in points)
    public static let maxIndicatorOffset: CGFloat = 80
    
    /// Maximum content offset for parallax effects (in points)
    public static let maxContentOffset: CGFloat = 300
    
    // MARK: - Directional Thresholds
    
    /// Angle threshold for horizontal gestures (in degrees)
    /// Horizontal gestures must be within this angle from 0° or 180°
    public static let horizontalAngleThreshold: CGFloat = 35.0
    
    /// Angle threshold for vertical gestures (in degrees)
    /// Vertical gestures must be within this angle from 90° or 270°
    public static let verticalAngleThreshold: CGFloat = 35.0
    
    // MARK: - Visual Feedback
    
    /// Standard icon size for gesture indicators (in points)
    public static let standardIconSize: CGFloat = 30
    
    /// Small icon size for compact indicators (in points)
    public static let smallIconSize: CGFloat = 20
    
    /// Frame size for icon containers (in points)
    public static let iconFrameSize: CGFloat = 44
    
    /// Large frame size for prominent icons (in points)
    public static let largeIconFrameSize: CGFloat = 80
    
    // MARK: - Shadow and Blur
    
    /// Standard shadow radius for icons (in points)
    public static let standardShadowRadius: CGFloat = 4
    
    /// Light blur radius for subtle effects (in points)
    public static let lightBlurRadius: CGFloat = 10
    
    /// Medium blur radius for moderate effects (in points)
    public static let mediumBlurRadius: CGFloat = 15
    
    /// Standard blur radius for gesture backgrounds (in points)
    public static let standardBlurRadius: CGFloat = 20
    
    /// Heavy blur radius for strong effects (in points)
    public static let heavyBlurRadius: CGFloat = 25
    
    /// Extended shadow radius for elevated elements (in points)
    public static let extendedShadowRadius: CGFloat = 15
    
    // MARK: - Opacity and Scale
    
    /// Minimum opacity for visual effects (0.0 to 1.0)
    public static let minimumOpacity: Double = 0.05
    
    /// Light opacity for subtle overlays (0.0 to 1.0)
    public static let lightOpacity: Double = 0.2
    
    /// Standard dimming opacity for backgrounds (0.0 to 1.0)
    public static let standardDimmingOpacity: Double = 0.3
    
    /// Default background opacity for overlays (0.0 to 1.0)
    public static let defaultBackgroundOpacity: Double = 0.5
    
    /// Minimum scale for gesture progress (1.0 = normal size)
    public static let minimumScale: CGFloat = 0.8
    
    /// Maximum scale for pop animation (1.0 = normal size)
    public static let popScale: CGFloat = 1.3
    
    /// Scale increment based on gesture progress
    public static let scaleIncrement: CGFloat = 0.4
    
    // MARK: - Progress Thresholds
    
    /// Progress threshold for triggering actions (0.0 to 1.0)
    public static let actionProgressThreshold: CGFloat = 0.7
    
    /// Haptic feedback threshold at 25% progress
    public static let hapticThreshold25: CGFloat = 0.25
    
    /// Haptic feedback threshold at 50% progress
    public static let hapticThreshold50: CGFloat = 0.50
    
    /// Haptic feedback threshold at 75% progress
    public static let hapticThreshold75: CGFloat = 0.75
    
    /// Haptic feedback threshold at 100% progress (completion)
    public static let hapticThresholdComplete: CGFloat = 1.0
    
    // MARK: - Progress Display
    
    /// Progress at which to show indicator at full opacity
    public static let indicatorFullOpacityProgress: CGFloat = 0.52
    
    /// Progress at which to start showing indicator
    public static let indicatorShowProgress: CGFloat = 0.05
    
    /// Multiplier for opacity fade-in effect
    public static let opacityFadeInMultiplier: CGFloat = 2.0
    
    // MARK: - Backdrop Layers
    
    /// Multiplier for outer backdrop layer size
    public static let outerBackdropMultiplier: CGFloat = 4.0
    
    /// Multiplier for inner backdrop layer size
    public static let innerBackdropMultiplier: CGFloat = 2.0
    
    // MARK: - Position Calculations
    
    /// Divisor for determining left/center/right regions (1/3 of width)
    public static let horizontalRegionDivisor: CGFloat = 3.0
    
    /// Divisor for offset calculations (1/2 for centering)
    public static let offsetDivisor: CGFloat = 2.0
    
    /// Multiplier for gesture indicator offset from translation (0.5 = half translation)
    public static let indicatorOffsetMultiplier: CGFloat = 0.5
}


