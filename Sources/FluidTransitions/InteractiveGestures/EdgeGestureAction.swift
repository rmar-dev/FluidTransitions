import CoreGraphics

// MARK: - Edge Gesture Action

/// Configuration for an edge gesture action
public struct EdgeGestureAction: Sendable {
    /// The direction that triggers this action
    public let direction: EdgeGestureDirection
    
    /// The edge inset for starting the gesture (in points)
    public let edgeInset: CGFloat
    
    /// The distance threshold for activation (in points)
    public let activationThreshold: CGFloat
    
    /// Whether to apply progressive blur during the gesture
    public let applyProgressiveBlur: Bool
    
    /// Maximum blur radius when fully activated
    public let maxBlurRadius: CGFloat
    
    /// Views to exclude from blur (e.g., settings button)
    public let excludedViewIdentifiers: Set<String>
    
    /// Whether to provide haptic feedback
    public let enableHapticFeedback: Bool
    
    /// Custom icon configuration for the gesture indicator
    public let customIcon: CustomGestureIcon?
    
    /// Whether to apply content offset during the gesture (e.g., parallax for back navigation)
    public let applyContentOffset: Bool
    
    /// Callback when gesture progress updates
    public let onProgress: (@Sendable (EdgeGestureProgress) -> Void)?
    
    /// Callback when gesture is activated
    public let onActivate: (@Sendable () -> Void)?
    
    /// Callback when gesture is cancelled
    public let onCancel: (@Sendable () -> Void)?
    
    public init(
        direction: EdgeGestureDirection,
        edgeInset: CGFloat = GestureConstants.narrowEdgeInset,
        activationThreshold: CGFloat = GestureConstants.longActivationThreshold,
        applyProgressiveBlur: Bool = true,
        maxBlurRadius: CGFloat = GestureConstants.standardBlurRadius,
        excludedViewIdentifiers: Set<String> = [],
        enableHapticFeedback: Bool = true,
        customIcon: CustomGestureIcon? = nil,
        applyContentOffset: Bool = false,
        onProgress: (@Sendable (EdgeGestureProgress) -> Void)? = nil,
        onActivate: (@Sendable () -> Void)? = nil,
        onCancel: (@Sendable () -> Void)? = nil
    ) {
        self.direction = direction
        self.edgeInset = edgeInset
        self.activationThreshold = activationThreshold
        self.applyProgressiveBlur = applyProgressiveBlur
        self.maxBlurRadius = maxBlurRadius
        self.excludedViewIdentifiers = excludedViewIdentifiers
        self.enableHapticFeedback = enableHapticFeedback
        self.customIcon = customIcon
        self.applyContentOffset = applyContentOffset
        self.onProgress = onProgress
        self.onActivate = onActivate
        self.onCancel = onCancel
    }
    
    // MARK: - Presets
    
    /// Gesture for opening settings from right edge
    /// - Parameters:
    ///   - customIcon: Optional custom icon configuration (e.g., gear icon matching button position)
    ///   - onActivate: Action to perform when gesture is activated
    public static func settingsFromRight(
        customIcon: CustomGestureIcon? = nil,
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .rightToLeft,
            edgeInset: GestureConstants.wideEdgeInset,
            activationThreshold: GestureConstants.standardActivationThreshold,
            applyProgressiveBlur: true,
            maxBlurRadius: GestureConstants.heavyBlurRadius,
            excludedViewIdentifiers: [IdentifierConstants.settingsButton],
            enableHapticFeedback: true,
            customIcon: customIcon,
            onActivate: onActivate
        )
    }
    
    /// Gesture for dismissing from top
    public static func dismissFromTop(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .topDown,
            edgeInset: GestureConstants.standardEdgeInset,
            activationThreshold: GestureConstants.extendedActivationThreshold,
            applyProgressiveBlur: false,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Gesture for pull to refresh from top
    public static func pullToRefresh(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .bottomUp,
            edgeInset: GestureConstants.reducedEdgeInset,
            activationThreshold: GestureConstants.standardActivationThreshold,
            applyProgressiveBlur: false,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Gesture for native iOS-style back navigation (swipe right from left edge)
    public static func nativeBackNavigation(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .leftToRight,
            edgeInset: GestureConstants.standardEdgeInset,
            activationThreshold: GestureConstants.standardActivationThreshold,
            applyProgressiveBlur: false,  // Native back doesn't blur, just slides
            maxBlurRadius: 0,
            excludedViewIdentifiers: [IdentifierConstants.backButton],
            enableHapticFeedback: true,
            applyContentOffset: true,  // Enable parallax offset for back navigation
            onActivate: onActivate
        )
    }
}


