import SwiftUI

// MARK: - Edge Gesture Proxy

/// A transparent overlay that captures edge gestures at the app level.
///
/// This is the recommended way to add edge gestures that work across your entire app,
/// including over ScrollViews, Lists, and other interactive content.
///
/// Usage:
/// ```swift
/// @main
/// struct MyApp: App {
///     var body: some Scene {
///         WindowGroup {
///             ContentView()
///                 .edgeGestureProxy(actions: [
///                     .nativeBackNavigation { /* dismiss */ }
///                 ])
///         }
///     }
/// }
/// ```
public extension View {
    /// Adds invisible edge gesture detection without interfering with normal interactions.
    ///
    /// This applies gestures directly to your content using simultaneous gesture recognition,
    /// allowing edge gestures to coexist with ScrollViews, Lists, and other interactive elements.
    ///
    /// - Parameter actions: Array of edge gesture actions to handle.
    /// - Returns: A view with edge gesture detection.
    func edgeGestureProxy(actions: [EdgeGestureAction]) -> some View {
        self.modifier(EdgeGestureProxyModifier(actions: actions))
    }
}

/// Edge gesture modifier that applies gestures directly to content
struct EdgeGestureProxyModifier: ViewModifier {
    let actions: [EdgeGestureAction]
    
    @State private var currentGesture: EdgeGestureDirection?
    @State private var gestureProgress: CGFloat = 0
    @State private var translation: CGSize = .zero
    @State private var isDragging = false
    @State private var hapticManager = HapticFeedbackManager()
    @State private var hasClaimedGesture = false
    @State private var initialTranslation: CGSize = .zero
    
    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: ViewSizeKey.self, value: geometry.size)
                }
            )
            .onPreferenceChange(ViewSizeKey.self) { _ in }
            .overlay(
                GeometryReader { geometry in
                    ZStack {
                        // Layer 1: Transparent gesture capture
                        Color.clear
                            .contentShape(Rectangle())
                            .simultaneousGesture(
                                DragGesture(minimumDistance: GestureConstants.minimumGestureDistance, coordinateSpace: .global)
                                    .onChanged { value in
                                        handleDragChanged(value, geometry: geometry)
                                    }
                                    .onEnded { value in
                                        handleDragEnded(value)
                                    }
                            )
                            .allowsHitTesting(false)
                            .zIndex(0)
                
                        // Layer 2: Dimming overlay
                        if isDragging, calculateBlurRadius() > 0 {
                            Color.black
                                .opacity(Double(gestureProgress) * 0.3)
                                .allowsHitTesting(false)
                                .ignoresSafeArea()
                                .zIndex(1)
                        }
                        
                        // Layer 3: Sharp indicator (highest z-index - never blurred)
                        if isDragging, let direction = currentGesture {
                            gestureIndicator(for: direction, in: geometry)
                                .allowsHitTesting(false)
                                .zIndex(999)
                        }
                    }
                    .allowsHitTesting(false)
                }
            )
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
            guard totalMovement > GestureConstants.minimumGestureDistance else {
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
                    FTLogger.debug("EdgeGestureProxy: Claimed", context: [
                        "direction": String(describing: detected),
                        "startX": startLocation.x,
                        "startY": startLocation.y,
                        "angle": calculateAngle(translation: currentTranslation)
                    ])
                } else {
                    // Direction doesn't match - let other gestures handle it
                    currentGesture = nil
                    return
                }
            } else {
                // Not an edge gesture, ignore
                return
            }
        }
        
        guard hasClaimedGesture,
              let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }) else {
            return
        }
        
        isDragging = true
        translation = currentTranslation
        
        // Calculate progress
        let distance = calculateDistance(for: direction, translation: currentTranslation)
        let progress = min(max(distance / action.activationThreshold, 0), 1.0)
        gestureProgress = progress
        
        // Callbacks
        action.onProgress?(EdgeGestureProgress(
            progress: progress,
            direction: direction,
            translation: currentTranslation,
            velocity: value.predictedEndTranslation
        ))
        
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
        let shouldActivate = distance >= action.activationThreshold || velocity > GestureConstants.velocityThreshold
        
        FTLogger.debug("EdgeGestureProxy: Ended", context: [
            "distance": distance,
            "velocity": velocity,
            "shouldActivate": shouldActivate
        ])
        
        withAnimation(.spring(response: AnimationConstants.quickSpringResponse, dampingFraction: AnimationConstants.standardDamping)) {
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
                if startLocation.x < edgeInset && translation.width >= 0 {
                    return .leftToRight
                }
            case .rightToLeft:
                if startLocation.x > geometry.size.width - edgeInset && translation.width <= 0 {
                    return .rightToLeft
                }
            case .topDown:
                if startLocation.y < edgeInset && translation.height >= 0 {
                    return .topDown
                }
            case .bottomUp:
                if startLocation.y > geometry.size.height - edgeInset && translation.height <= 0 {
                    return .bottomUp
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
        let horizontalThreshold: CGFloat = GestureConstants.horizontalAngleThreshold
        let verticalThreshold: CGFloat = GestureConstants.verticalAngleThreshold
        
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
        guard let action = actions.first(where: { $0.direction == currentGesture }),
              action.applyProgressiveBlur else {
            return 0
        }
        return action.maxBlurRadius * gestureProgress
    }
    
    // MARK: - Visual Feedback
    
    @ViewBuilder
    private func gestureIndicator(for direction: EdgeGestureDirection, in geometry: GeometryProxy) -> some View {
        let config = indicatorConfig(for: direction)
        let action = actions.first(where: { $0.direction == direction })
        let customIcon = action?.customIcon
        
        // Use custom icon if provided, otherwise use default
        let iconName = customIcon?.iconName ?? config.icon
        let iconSize = customIcon?.size ?? GestureConstants.standardIconSize
        let iconAlignment = customIcon?.alignment ?? config.alignment
        let iconOffset = customIcon?.offset ?? config.offset
        let iconColor = customIcon?.color ?? .white
        let showBackground = customIcon?.showBackground ?? true
        let animateScale = customIcon?.animateScale ?? true
        let frameSize = customIcon?.frameSize
        let applyBlurBackdrop = customIcon?.applyBlurBackdrop ?? true
        let blurRadius = customIcon?.blurRadius ?? GestureConstants.lightBlurRadius
        
        // Icon appears on top of blur, unaffected by blur effect
        ZStack {
            // Blur backdrop layer
            if applyBlurBackdrop {
                proxyBlurBackdropLayer(frameSize: frameSize ?? 44, blurRadius: blurRadius)
            }
            
            // Main icon
            proxyIconView(
                iconName: iconName,
                iconSize: iconSize,
                iconColor: iconColor,
                frameSize: frameSize,
                showBackground: showBackground,
                customIcon: customIcon
            )
        }
        .scaleEffect(animateScale ? (GestureConstants.minimumScale + (gestureProgress * GestureConstants.scaleIncrement)) : 1.0)
        .opacity(min(gestureProgress * GestureConstants.opacityFadeInMultiplier, 1.0))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: iconAlignment)
        .offset(iconOffset)
    }
    
    @ViewBuilder
    private func proxyBlurBackdropLayer(frameSize: CGFloat, blurRadius: CGFloat) -> some View {
        // Backdrop blur layer - blurs content behind the icon
        ZStack {
            // Dark tinted backdrop for contrast
            Circle()
                .fill(.black.opacity(GestureConstants.lightOpacity))
                .frame(
                    width: frameSize + (blurRadius * GestureConstants.outerBackdropMultiplier),
                    height: frameSize + (blurRadius * GestureConstants.outerBackdropMultiplier)
                )
            
            // Material backdrop blur
            Circle()
                .fill(.ultraThinMaterial)
                .frame(
                    width: frameSize + (blurRadius * GestureConstants.innerBackdropMultiplier),
                    height: frameSize + (blurRadius * GestureConstants.innerBackdropMultiplier)
                )
        }
    }
    
    @ViewBuilder
    private func proxyIconView(
        iconName: String,
        iconSize: CGFloat,
        iconColor: Color,
        frameSize: CGFloat?,
        showBackground: Bool,
        customIcon: CustomGestureIcon?
    ) -> some View {
        let icon = Image(systemName: iconName)
            .font(.system(size: iconSize, weight: .bold))
            .foregroundStyle(iconColor)
        
        if let frameSize = frameSize {
            icon
                .frame(width: frameSize, height: frameSize)
                .modifier(ProxyIconBackgroundModifier(
                    showBackground: showBackground,
                    backgroundColor: customIcon?.backgroundColor,
                    frameSize: frameSize,
                    shadowRadius: customIcon?.shadowRadius
                ))
        } else {
            icon
                .padding(GestureConstants.smallIconSize)
                .modifier(ProxyIconBackgroundModifier(
                    showBackground: showBackground,
                    backgroundColor: customIcon?.backgroundColor,
                    frameSize: GestureConstants.largeIconFrameSize,
                    shadowRadius: customIcon?.shadowRadius
                ))
        }
    }
    
    private func indicatorConfig(for direction: EdgeGestureDirection) -> (alignment: Alignment, icon: String, offset: CGSize) {
        let maxOffset = GestureConstants.maxIndicatorOffset
        let offsetMultiplier = GestureConstants.indicatorOffsetMultiplier
        
        switch direction {
        case .leftToRight:
            return (.leading, IconConstants.chevronRight, CGSize(width: min(translation.width * offsetMultiplier, maxOffset), height: 0))
        case .rightToLeft:
            return (.trailing, IconConstants.chevronLeft, CGSize(width: max(translation.width * offsetMultiplier, -maxOffset), height: 0))
        case .topDown:
            return (.top, IconConstants.chevronDown, CGSize(width: 0, height: min(translation.height * offsetMultiplier, maxOffset)))
        case .bottomUp:
            return (.bottom, IconConstants.chevronUp, CGSize(width: 0, height: max(translation.height * offsetMultiplier, -maxOffset)))
        }
    }
}

// MARK: - Proxy Icon Background Modifier

private struct ProxyIconBackgroundModifier: ViewModifier {
    let showBackground: Bool
    let backgroundColor: Color?
    let frameSize: CGFloat
    let shadowRadius: CGFloat?
    
    func body(content: Content) -> some View {
        if showBackground {
            if let backgroundColor = backgroundColor {
                // Custom background color
                content
                    .background(
                        Circle()
                            .fill(backgroundColor.gradient)
                    )
                    .clipShape(Circle())
                    .shadow(radius: shadowRadius ?? 0)
            } else {
                // Default material background
                content
                    .background(
                        ZStack {
                            Circle().fill(Color.black.opacity(GestureConstants.standardDimmingOpacity))
                            Circle().fill(.ultraThinMaterial)
                            Circle().stroke(.white.opacity(0.6), lineWidth: 2)
                        }
                    )
                    .shadow(color: .black.opacity(GestureConstants.defaultBackgroundOpacity), radius: GestureConstants.extendedShadowRadius, x: 0, y: 5)
            }
        } else {
            content
        }
    }
}

// MARK: - Preference Key for View Size

private struct ViewSizeKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

