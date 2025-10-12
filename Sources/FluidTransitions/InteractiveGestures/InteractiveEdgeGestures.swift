import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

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

// MARK: - Gesture Progress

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
    
    /// Callback when gesture progress updates
    public let onProgress: (@Sendable (EdgeGestureProgress) -> Void)?
    
    /// Callback when gesture is activated
    public let onActivate: (@Sendable () -> Void)?
    
    /// Callback when gesture is cancelled
    public let onCancel: (@Sendable () -> Void)?
    
    public init(
        direction: EdgeGestureDirection,
        edgeInset: CGFloat = 30,
        activationThreshold: CGFloat = 150,
        applyProgressiveBlur: Bool = true,
        maxBlurRadius: CGFloat = 20,
        excludedViewIdentifiers: Set<String> = [],
        enableHapticFeedback: Bool = true,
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
        self.onProgress = onProgress
        self.onActivate = onActivate
        self.onCancel = onCancel
    }
    
    // MARK: - Presets
    
    /// Gesture for opening settings from right edge
    public static func settingsFromRight(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .rightToLeft,
            edgeInset: 60,
            activationThreshold: 80,
            applyProgressiveBlur: true,
            maxBlurRadius: 25,
            excludedViewIdentifiers: ["settings-button"],
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Gesture for dismissing from top
    public static func dismissFromTop(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .topDown,
            edgeInset: 50,
            activationThreshold: 100,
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
            edgeInset: 40,
            activationThreshold: 80,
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
            edgeInset: 50,
            activationThreshold: 80,
            applyProgressiveBlur: false,  // Native back doesn't blur, just slides
            maxBlurRadius: 0,
            excludedViewIdentifiers: ["back-button"],
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
}

// MARK: - Haptic Feedback Manager

#if canImport(UIKit)
actor HapticFeedbackManager {
    private var lastFeedbackProgress: CGFloat = 0
    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let selectionGenerator = UISelectionFeedbackGenerator()
    
    init() {
        impactGenerator.prepare()
        selectionGenerator.prepare()
    }
    
    func triggerProgressFeedback(progress: CGFloat) {
        // Trigger feedback at 25%, 50%, 75%, and 100%
        let thresholds: [CGFloat] = [0.25, 0.5, 0.75, 1.0]
        
        for threshold in thresholds {
            if progress >= threshold && lastFeedbackProgress < threshold {
                Task { @MainActor in
                    if threshold == 1.0 {
                        self.impactGenerator.impactOccurred(intensity: 1.0)
                    } else {
                        self.selectionGenerator.selectionChanged()
                    }
                }
                lastFeedbackProgress = threshold
                break
            }
        }
    }
    
    func reset() {
        lastFeedbackProgress = 0
        impactGenerator.prepare()
        selectionGenerator.prepare()
    }
}
#else
// Fallback for platforms without UIKit
actor HapticFeedbackManager {
    private var lastFeedbackProgress: CGFloat = 0
    
    init() {}
    
    func triggerProgressFeedback(progress: CGFloat) {
        // No-op on non-UIKit platforms
    }
    
    func reset() {
        lastFeedbackProgress = 0
    }
}
#endif

// MARK: - Interactive Edge Gestures Modifier

public extension View {
    /// Adds interactive edge gestures with progressive effects
    ///
    /// Example:
    /// ```swift
    /// ContentView()
    ///     .interactiveEdgeGestures(actions: [
    ///         .settingsFromRight {
    ///             showSettings = true
    ///         }
    ///     ])
    /// ```
    func interactiveEdgeGestures(
        actions: [EdgeGestureAction]
    ) -> some View {
        self.modifier(
            InteractiveEdgeGesturesModifier(actions: actions)
        )
    }
}

struct InteractiveEdgeGesturesModifier: ViewModifier {
    let actions: [EdgeGestureAction]
    
    @State private var currentGesture: EdgeGestureDirection?
    @State private var gestureProgress: CGFloat = 0
    @State private var translation: CGSize = .zero
    @State private var isDragging = false
    @State private var hapticManager = HapticFeedbackManager()
    @State private var hasClaimedGesture = false
    @State private var initialTranslation: CGSize = .zero
    
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.colorScheme) var colorScheme
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            ZStack {
                // Layer 1: Blurred content (lowest)
                content
                    .blur(radius: calculateBlurRadius())
                    .scaleEffect(calculateScale())
                    .offset(calculateContentOffset())
                    .shadow(
                        color: calculateShadowColor(),
                        radius: calculateShadowRadius(),
                        x: calculateShadowX(),
                        y: 0
                    )
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                handleDragChanged(value, geometry: geometry)
                            }
                            .onEnded { value in
                                handleDragEnded(value)
                            }
                    )
                    .zIndex(0)
                
                // Layer 2: Dimming overlay (middle)
                if isDragging, calculateBlurRadius() > 0 {
                    Color.black
                        .opacity(Double(gestureProgress) * 0.3)
                        .allowsHitTesting(false)
                        .ignoresSafeArea()
                        .zIndex(1)
                }
                
                // Layer 3: Sharp indicator (top - never blurred)
                if isDragging, let direction = currentGesture {
                    gestureIndicator(for: direction, in: geometry)
                        .allowsHitTesting(false)
                        .zIndex(999)
                }
            }
        }
    }
    
    // MARK: - Gesture Handling
    
    private func handleDragChanged(_ value: DragGesture.Value, geometry: GeometryProxy) {
        let startLocation = value.startLocation
        let currentTranslation = value.translation
        
        // Determine if gesture started from an edge and check directional priority
        if currentGesture == nil {
            // Store initial translation for directional detection
            if initialTranslation == .zero {
                initialTranslation = currentTranslation
            }
            
            // Wait for minimum movement before claiming gesture (like native behavior)
            let totalMovement = sqrt(pow(currentTranslation.width, 2) + pow(currentTranslation.height, 2))
            guard totalMovement > 10 else {
                return // Wait for more movement to determine direction
            }
            
            currentGesture = detectEdgeGesture(
                startLocation: startLocation,
                translation: currentTranslation,
                in: geometry
            )
            
            if let detected = currentGesture {
                // Check directional priority - only claim if moving in the correct direction
                if shouldClaimGesture(direction: detected, translation: currentTranslation) {
                    hasClaimedGesture = true
                    FTLogger.debug("Edge gesture claimed", context: [
                        "direction": String(describing: detected),
                        "startX": startLocation.x,
                        "startY": startLocation.y,
                        "angle": calculateAngle(translation: currentTranslation)
                    ])
                } else {
                    // Direction doesn't match - let other gestures handle it (e.g., ScrollView)
                    currentGesture = nil
                    return
                }
            }
        }
        
        guard hasClaimedGesture,
              let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }) else {
            return
        }
        
        isDragging = true
        translation = currentTranslation
        
        // Calculate progress based on direction
        let distance = calculateDistance(for: direction, translation: currentTranslation)
        let progress = min(max(distance / action.activationThreshold, 0), 1.0)
        gestureProgress = progress
        
        // Create progress object
        let gestureProgressObj = EdgeGestureProgress(
            progress: progress,
            direction: direction,
            translation: currentTranslation,
            velocity: value.predictedEndTranslation
        )
        
        // Trigger callbacks
        action.onProgress?(gestureProgressObj)
        
        // Haptic feedback
        if action.enableHapticFeedback {
            Task {
                await hapticManager.triggerProgressFeedback(progress: progress)
            }
        }
    }
    
    private func handleDragEnded(_ value: DragGesture.Value) {
        guard let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }) else {
            resetGesture()
            return
        }
        
        let distance = calculateDistance(for: direction, translation: value.translation)
        let velocity = calculateVelocity(for: direction, predictedEnd: value.predictedEndTranslation)
        
        // Check if activation threshold is met
        let shouldActivate = distance >= action.activationThreshold || velocity > 500
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            if shouldActivate {
                action.onActivate?()
            } else {
                action.onCancel?()
            }
            resetGesture()
        }
    }
    
    private func resetGesture() {
        currentGesture = nil
        gestureProgress = 0
        translation = .zero
        isDragging = false
        hasClaimedGesture = false
        initialTranslation = .zero
        Task {
            await hapticManager.reset()
        }
    }
    
    // MARK: - Edge Detection
    
    private func detectEdgeGesture(
        startLocation: CGPoint,
        translation: CGSize,
        in geometry: GeometryProxy
    ) -> EdgeGestureDirection? {
        for action in actions {
            let edgeInset = action.edgeInset
            
            switch action.direction {
            case .leftToRight:
                // Check if started from left edge and dragging right
                if startLocation.x < edgeInset {
                    // Allow detection with minimal movement (>= 0 instead of > 0)
                    if translation.width >= 0 {
                        return .leftToRight
                    }
                }
            case .rightToLeft:
                // Check if started from right edge and dragging left
                if startLocation.x > geometry.size.width - edgeInset {
                    if translation.width <= 0 {
                        return .rightToLeft
                    }
                }
            case .topDown:
                // Check if started from top edge and dragging down
                if startLocation.y < edgeInset {
                    if translation.height >= 0 {
                        return .topDown
                    }
                }
            case .bottomUp:
                // Check if started from bottom edge and dragging up
                if startLocation.y > geometry.size.height - edgeInset {
                    if translation.height <= 0 {
                        return .bottomUp
                    }
                }
            }
        }
        return nil
    }
    
    /// Determines if the gesture should be claimed based on directional priority
    /// This mimics native iOS behavior where horizontal swipes get priority for horizontal gestures
    /// and vertical swipes get priority for vertical gestures (allowing ScrollViews to work)
    private func shouldClaimGesture(direction: EdgeGestureDirection, translation: CGSize) -> Bool {
        let angle = calculateAngle(translation: translation)
        let absAngle = abs(angle)
        
        // Define directional thresholds (in degrees)
        // Native iOS uses approximately 30-35 degrees for swipe-back
        let horizontalThreshold: CGFloat = 35.0
        let verticalThreshold: CGFloat = 35.0
        
        switch direction {
        case .leftToRight, .rightToLeft:
            // For horizontal gestures, angle should be close to 0° or 180° (within threshold)
            // This means predominantly horizontal movement
            return absAngle < horizontalThreshold || absAngle > (180 - horizontalThreshold)
            
        case .topDown, .bottomUp:
            // For vertical gestures, angle should be close to 90° or 270° (within threshold)
            // This means predominantly vertical movement
            return absAngle > (90 - verticalThreshold) && absAngle < (90 + verticalThreshold)
        }
    }
    
    /// Calculates the angle of the gesture in degrees
    /// 0° = right, 90° = down, 180° = left, 270° = up
    private func calculateAngle(translation: CGSize) -> CGFloat {
        let radians = atan2(translation.height, translation.width)
        let degrees = radians * 180 / .pi
        return degrees
    }
    
    // MARK: - Calculations
    
    private func calculateDistance(for direction: EdgeGestureDirection, translation: CGSize) -> CGFloat {
        switch direction {
        case .leftToRight:
            return max(translation.width, 0)
        case .rightToLeft:
            return max(-translation.width, 0)
        case .topDown:
            return max(translation.height, 0)
        case .bottomUp:
            return max(-translation.height, 0)
        }
    }
    
    private func calculateVelocity(for direction: EdgeGestureDirection, predictedEnd: CGSize) -> CGFloat {
        switch direction {
        case .leftToRight:
            return max(predictedEnd.width, 0)
        case .rightToLeft:
            return max(-predictedEnd.width, 0)
        case .topDown:
            return max(predictedEnd.height, 0)
        case .bottomUp:
            return max(-predictedEnd.height, 0)
        }
    }
    
    private func calculateBlurRadius() -> CGFloat {
        // Respect reduce motion preference
        guard !reduceMotion,
              let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }),
              action.applyProgressiveBlur else {
            return 0
        }
        
        return action.maxBlurRadius * gestureProgress
    }
    
    private func calculateScale() -> CGFloat {
        // Always keep 1:1 scale - blur provides enough visual feedback
        return 1.0
    }
    
    private func calculateContentOffset() -> CGSize {
        guard let direction = currentGesture else {
            return .zero
        }
        
        // For native back navigation, content follows finger with parallax
        if direction == .leftToRight {
            let maxOffset: CGFloat = 300 // Max offset for back gesture
            let offset = min(translation.width, maxOffset)
            return CGSize(width: offset, height: 0)
        }
        
        // For other gestures, no offset (they use blur/scale instead)
        return .zero
    }
    
    private func calculateShadowColor() -> Color {
        guard let direction = currentGesture else {
            return .clear
        }
        
        // Add shadow for back navigation to simulate depth
        if direction == .leftToRight {
            return .black.opacity(0.2 * gestureProgress)
        }
        
        return .clear
    }
    
    private func calculateShadowRadius() -> CGFloat {
        guard let direction = currentGesture else {
            return 0
        }
        
        if direction == .leftToRight {
            return 20 * gestureProgress
        }
        
        return 0
    }
    
    private func calculateShadowX() -> CGFloat {
        guard let direction = currentGesture else {
            return 0
        }
        
        if direction == .leftToRight {
            return -10 // Shadow on the left edge
        }
        
        return 0
    }
    
    // MARK: - Visual Feedback
    
    @ViewBuilder
    private func gestureIndicator(for direction: EdgeGestureDirection, in geometry: GeometryProxy) -> some View {
        let config = indicatorConfig(for: direction)
        
        // Icon appears on top of blur, unaffected by blur effect
        Image(systemName: config.icon)
            .font(.system(size: 30, weight: .bold))
            .foregroundStyle(.white)
            .padding(20)
            .background(
                ZStack {
                    // Solid background to ensure visibility on top of blur
                    Circle()
                        .fill(Color.black.opacity(0.4))
                    
                    // Material layer for depth
                    Circle()
                        .fill(.ultraThinMaterial)
                    
                    // Border for definition
                    Circle()
                        .stroke(.white.opacity(0.6), lineWidth: 2)
                }
            )
            .shadow(color: .black.opacity(0.5), radius: 15, x: 0, y: 5)
            .scaleEffect(0.8 + (gestureProgress * 0.4)) // Grow with progress
            .opacity(min(gestureProgress * 2, 1.0)) // Fade in
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: config.alignment)
            .offset(config.offset)
            .allowsHitTesting(false)
    }
    
    private func indicatorConfig(for direction: EdgeGestureDirection) -> (alignment: Alignment, icon: String, offset: CGSize) {
        switch direction {
        case .leftToRight:
            return (.leading, "chevron.right", CGSize(width: min(translation.width * 0.5, 80), height: 0))
        case .rightToLeft:
            return (.trailing, "chevron.left", CGSize(width: max(translation.width * 0.5, -80), height: 0))
        case .topDown:
            return (.top, "chevron.down", CGSize(width: 0, height: min(translation.height * 0.5, 80)))
        case .bottomUp:
            return (.bottom, "chevron.up", CGSize(width: 0, height: max(translation.height * 0.5, -80)))
        }
    }
}

// MARK: - View Identifier Modifier

public extension View {
    /// Marks a view to be excluded from blur during gestures
    func excludeFromGestureBlur(identifier: String) -> some View {
        self.accessibilityIdentifier("gesture-exclude-\(identifier)")
    }
}

