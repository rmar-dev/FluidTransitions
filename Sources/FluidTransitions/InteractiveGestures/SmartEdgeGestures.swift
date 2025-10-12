import SwiftUI

// MARK: - Smart Edge Gestures

/// A navigation-aware edge gesture system that automatically respects navigation depth.
///
/// This modifier intelligently filters gestures based on navigation state:
/// - **Root view (depth 0)**: All edge gestures available
/// - **Deep views (depth > 0)**: Left edge reserved for native back navigation
///
/// Example:
/// ```swift
/// NavigationStack(path: $path) {
///     ContentView()
///         .smartEdgeGestures(
///             navigationPath: $path,
///             actions: [
///                 .leftEdge { showMainMenu = true },  // Only on root
///                 .rightEdge { showSettings = true }  // Always available
///             ]
///         )
/// }
/// ```
public extension View {
    /// Adds smart edge gestures that respect navigation depth
    ///
    /// - Parameters:
    ///   - navigationPath: Binding to the navigation path (used to determine depth)
    ///   - actions: Array of smart edge gesture actions
    /// - Returns: A view with navigation-aware edge gestures
    func smartEdgeGestures(
        navigationPath: Binding<NavigationPath>,
        actions: [SmartEdgeGestureAction]
    ) -> some View {
        self.modifier(
            SmartEdgeGesturesModifier(
                navigationPath: navigationPath,
                actions: actions
            )
        )
    }
    
    /// Adds smart edge gestures with manual depth tracking
    ///
    /// - Parameters:
    ///   - navigationDepth: Current navigation depth (0 = root)
    ///   - actions: Array of smart edge gesture actions
    /// - Returns: A view with navigation-aware edge gestures
    func smartEdgeGestures(
        navigationDepth: Int,
        actions: [SmartEdgeGestureAction]
    ) -> some View {
        self.modifier(
            SmartEdgeGesturesModifier(
                navigationDepth: navigationDepth,
                actions: actions
            )
        )
    }
}

// MARK: - Smart Edge Gesture Action

/// Configuration for a smart edge gesture that respects navigation state
public struct SmartEdgeGestureAction: Sendable {
    /// The edge direction for this gesture
    public let edge: SmartEdge
    
    /// Edge inset for triggering the gesture (in points)
    public let edgeInset: CGFloat
    
    /// Distance threshold for activation (in points)
    public let activationThreshold: CGFloat
    
    /// Whether to apply progressive blur during the gesture
    public let applyProgressiveBlur: Bool
    
    /// Maximum blur radius when fully activated
    public let maxBlurRadius: CGFloat
    
    /// Whether to provide haptic feedback
    public let enableHapticFeedback: Bool
    
    /// Custom icon configuration for the gesture indicator
    public let customIcon: CustomGestureIcon?
    
    /// Accessibility label for this gesture
    public let accessibilityLabel: String?
    
    /// Accessibility hint describing what the gesture does
    public let accessibilityHint: String?
    
    /// Callback when gesture progress updates
    public let onProgress: (@Sendable (SmartGestureProgress) -> Void)?
    
    /// Callback when gesture is activated
    public let onActivate: (@Sendable () -> Void)?
    
    /// Callback when gesture is cancelled
    public let onCancel: (@Sendable () -> Void)?
    
    /// Alternative action for accessibility (button press, voice control, etc.)
    public let alternativeAction: (@Sendable () -> Void)?
    
    public init(
        edge: SmartEdge,
        edgeInset: CGFloat = 50,
        activationThreshold: CGFloat = 100,
        applyProgressiveBlur: Bool = false,
        maxBlurRadius: CGFloat = 20,
        enableHapticFeedback: Bool = true,
        customIcon: CustomGestureIcon? = nil,
        accessibilityLabel: String? = nil,
        accessibilityHint: String? = nil,
        onProgress: (@Sendable (SmartGestureProgress) -> Void)? = nil,
        onActivate: (@Sendable () -> Void)? = nil,
        onCancel: (@Sendable () -> Void)? = nil,
        alternativeAction: (@Sendable () -> Void)? = nil
    ) {
        self.edge = edge
        self.edgeInset = edgeInset
        self.activationThreshold = activationThreshold
        self.applyProgressiveBlur = applyProgressiveBlur
        self.maxBlurRadius = maxBlurRadius
        self.enableHapticFeedback = enableHapticFeedback
        self.customIcon = customIcon
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityHint = accessibilityHint
        self.onProgress = onProgress
        self.onActivate = onActivate
        self.onCancel = onCancel
        self.alternativeAction = alternativeAction
    }
    
    // MARK: - Convenience Initializers
    
    /// Gesture for left edge (only fires on root view)
    public static func leftEdge(
        accessibilityLabel: String = "Open menu",
        customIcon: CustomGestureIcon? = nil,
        onActivate: @escaping @Sendable () -> Void
    ) -> SmartEdgeGestureAction {
        SmartEdgeGestureAction(
            edge: .left,
            edgeInset: 50,
            activationThreshold: 80,
            applyProgressiveBlur: true,
            maxBlurRadius: 20,
            customIcon: customIcon,
            accessibilityLabel: accessibilityLabel,
            accessibilityHint: "Swipe from left edge to \(accessibilityLabel.lowercased())",
            onActivate: onActivate,
            alternativeAction: onActivate
        )
    }
    
    /// Gesture for right edge (always available)
    public static func rightEdge(
        accessibilityLabel: String = "Open settings",
        customIcon: CustomGestureIcon? = nil,
        onActivate: @escaping @Sendable () -> Void
    ) -> SmartEdgeGestureAction {
        SmartEdgeGestureAction(
            edge: .right,
            edgeInset: 60,
            activationThreshold: 80,
            applyProgressiveBlur: true,
            maxBlurRadius: 25,
            customIcon: customIcon,
            accessibilityLabel: accessibilityLabel,
            accessibilityHint: "Swipe from right edge to \(accessibilityLabel.lowercased())",
            onActivate: onActivate,
            alternativeAction: onActivate
        )
    }
    
    /// Gesture for top edge (always available)
    public static func topEdge(
        accessibilityLabel: String = "Pull down",
        customIcon: CustomGestureIcon? = nil,
        onActivate: @escaping @Sendable () -> Void
    ) -> SmartEdgeGestureAction {
        SmartEdgeGestureAction(
            edge: .top,
            edgeInset: 50,
            activationThreshold: 100,
            applyProgressiveBlur: true,
            maxBlurRadius: 15,
            customIcon: customIcon,
            accessibilityLabel: accessibilityLabel,
            accessibilityHint: "Swipe from top edge to \(accessibilityLabel.lowercased())",
            onActivate: onActivate,
            alternativeAction: onActivate
        )
    }
    
    /// Gesture for bottom edge (always available)
    public static func bottomEdge(
        accessibilityLabel: String = "Quick actions",
        customIcon: CustomGestureIcon? = nil,
        onActivate: @escaping @Sendable () -> Void
    ) -> SmartEdgeGestureAction {
        SmartEdgeGestureAction(
            edge: .bottom,
            edgeInset: 40,
            activationThreshold: 80,
            applyProgressiveBlur: true,
            maxBlurRadius: 15,
            customIcon: customIcon,
            accessibilityLabel: accessibilityLabel,
            accessibilityHint: "Swipe from bottom edge to open \(accessibilityLabel.lowercased())",
            onActivate: onActivate,
            alternativeAction: onActivate
        )
    }
}

// MARK: - Smart Edge

/// Smart edge that respects navigation depth
public enum SmartEdge: Sendable {
    case left   // Only available on root view
    case right  // Always available
    case top    // Always available
    case bottom // Always available
    
    /// Converts to EdgeGestureDirection
    var toEdgeGestureDirection: EdgeGestureDirection {
        switch self {
        case .left: return .leftToRight
        case .right: return .rightToLeft
        case .top: return .topDown
        case .bottom: return .bottomUp
        }
    }
}

// MARK: - Smart Gesture Progress

/// Progress information for smart gestures
public struct SmartGestureProgress: Sendable {
    /// The current progress value (0.0 to 1.0)
    public let progress: CGFloat
    
    /// The edge being swiped
    public let edge: SmartEdge
    
    /// The translation in points
    public let translation: CGSize
    
    /// The velocity of the gesture
    public let velocity: CGSize
    
    /// Current navigation depth
    public let navigationDepth: Int
    
    /// Whether the gesture has reached the activation threshold
    public var isActive: Bool {
        progress >= 1.0
    }
}

// MARK: - Smart Edge Gestures Modifier

struct SmartEdgeGesturesModifier: ViewModifier {
    let navigationPath: Binding<NavigationPath>?
    let navigationDepth: Int?
    let actions: [SmartEdgeGestureAction]
    
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) var voiceOverEnabled
    
    init(navigationPath: Binding<NavigationPath>, actions: [SmartEdgeGestureAction]) {
        self.navigationPath = navigationPath
        self.navigationDepth = nil
        self.actions = actions
    }
    
    init(navigationDepth: Int, actions: [SmartEdgeGestureAction]) {
        self.navigationPath = nil
        self.navigationDepth = navigationDepth
        self.actions = actions
    }
    
    func body(content: Content) -> some View {
        let currentDepth = navigationDepth ?? navigationPath?.wrappedValue.count ?? 0
        let filteredActions = filterActions(forDepth: currentDepth)
        
        content
            .overlay {
                if voiceOverEnabled {
                    // Provide accessible buttons when VoiceOver is enabled
                    AccessibleGestureButtons(actions: filteredActions)
                }
            }
            .interactiveEdgeGestures(
                actions: filteredActions.map { action in
                    EdgeGestureAction(
                        direction: action.edge.toEdgeGestureDirection,
                        edgeInset: action.edgeInset,
                        activationThreshold: action.activationThreshold,
                        applyProgressiveBlur: action.applyProgressiveBlur && !reduceMotion,
                        maxBlurRadius: action.maxBlurRadius,
                        enableHapticFeedback: action.enableHapticFeedback,
                        customIcon: action.customIcon,
                        onProgress: { progress in
                            action.onProgress?(SmartGestureProgress(
                                progress: progress.progress,
                                edge: action.edge,
                                translation: progress.translation,
                                velocity: progress.velocity,
                                navigationDepth: currentDepth
                            ))
                        },
                        onActivate: action.onActivate,
                        onCancel: action.onCancel
                    )
                }
            )
    }
    
    private func filterActions(forDepth depth: Int) -> [SmartEdgeGestureAction] {
        actions.filter { action in
            // Left edge only available on root view (depth 0)
            if action.edge == .left && depth > 0 {
                FTLogger.debug("SmartEdgeGestures: Filtering left edge", context: [
                    "reason": "Navigation depth > 0",
                    "depth": depth
                ])
                return false
            }
            return true
        }
    }
}

// MARK: - Accessible Gesture Buttons

/// Provides accessible button alternatives for gestures when VoiceOver is enabled
struct AccessibleGestureButtons: View {
    let actions: [SmartEdgeGestureAction]
    
    var body: some View {
        ForEach(Array(actions.enumerated()), id: \.offset) { index, action in
            if let alternativeAction = action.alternativeAction,
               let label = action.accessibilityLabel {
                Button(action: alternativeAction) {
                    EmptyView()
                }
                .accessibilityLabel(label)
                .accessibilityHint(action.accessibilityHint ?? "")
                .frame(width: 0, height: 0)
                .opacity(0)
            }
        }
    }
}

