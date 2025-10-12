import SwiftUI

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
        let shouldActivate = distance >= action.activationThreshold || velocity > GestureConstants.velocityThreshold
        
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
        guard let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }),
              action.applyContentOffset else {
            return .zero
        }
        
        // For gestures with content offset enabled (e.g., native back navigation)
        if direction == .leftToRight {
            let offset = min(translation.width, GestureConstants.maxContentOffset)
            return CGSize(width: offset, height: 0)
        }
        
        // For other gestures, no offset
        return .zero
    }
    
    private func calculateShadowColor() -> Color {
        guard let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }),
              action.applyContentOffset else {
            return .clear
        }
        
        // Add shadow for back navigation to simulate depth
        if direction == .leftToRight {
            return .black.opacity(GestureConstants.lightOpacity * Double(gestureProgress))
        }
        
        return .clear
    }
    
    private func calculateShadowRadius() -> CGFloat {
        guard let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }),
              action.applyContentOffset else {
            return 0
        }
        
        if direction == .leftToRight {
            return GestureConstants.standardBlurRadius * gestureProgress
        }
        
        return 0
    }
    
    private func calculateShadowX() -> CGFloat {
        guard let direction = currentGesture,
              let action = actions.first(where: { $0.direction == direction }),
              action.applyContentOffset else {
            return 0
        }
        
        if direction == .leftToRight {
            return -GestureConstants.lightBlurRadius // Shadow on the left edge
        }
        
        return 0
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
        
        let _ = FTLogger.debug("Displaying gesture indicator", context: [
            "direction": String(describing: direction),
            "iconName": iconName,
            "alignment": String(describing: iconAlignment),
            "offset.width": iconOffset.width,
            "offset.height": iconOffset.height,
            "geometry.size.width": geometry.size.width,
            "geometry.size.height": geometry.size.height,
            "isCustomIcon": customIcon != nil
        ])
        
        // Icon appears on top of blur, unaffected by blur effect
        ZStack {
            // Blur backdrop layer
            if applyBlurBackdrop {
                blurBackdropLayer(frameSize: frameSize ?? GestureConstants.iconFrameSize, blurRadius: blurRadius)
            }
            
            // Main icon
            iconView(
                iconName: iconName,
                iconSize: iconSize,
                iconColor: iconColor,
                frameSize: frameSize,
                showBackground: showBackground,
                customIcon: customIcon
            )
            
            // Debug: Capture actual rendered position (only log once per gesture)
            if gestureProgress > GestureConstants.actionProgressThreshold && gestureProgress < GestureConstants.indicatorFullOpacityProgress {
                Color.clear
                    .frame(width: 1, height: 1)
                    .background(
                        GeometryReader { iconGeometry in
                            let actualFrame = iconGeometry.frame(in: .global)
                            let _ = FTLogger.debug("Gesture indicator ACTUAL rendered position", context: [
                                "direction": String(describing: direction),
                                "iconName": iconName,
                                "actualCenter.x": actualFrame.midX,
                                "actualCenter.y": actualFrame.midY,
                                "actualOrigin.x": actualFrame.origin.x,
                                "actualOrigin.y": actualFrame.origin.y,
                                "actualWidth": actualFrame.width,
                                "actualHeight": actualFrame.height
                            ])
                            Color.clear
                        }
                    )
            }
        }
        .opacity(gestureProgress > GestureConstants.minimumOpacity ? 1.0 : 0.0)  // Instant appear/disappear
        .scaleEffect(iconScale(for: gestureProgress, animateScale: animateScale, enablePop: customIcon?.enablePopAnimation ?? true))
        .animation(.spring(response: AnimationConstants.bouncySpringResponse, dampingFraction: AnimationConstants.popDamping, blendDuration: 0), value: gestureProgress >= GestureConstants.actionProgressThreshold)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: iconAlignment)
        .offset(iconOffset)
        .allowsHitTesting(false)
    }
    
    // Icon scale animation - gradual grow, snappy pop at threshold (configurable)
    private func iconScale(for progress: CGFloat, animateScale: Bool, enablePop: Bool) -> CGFloat {
        guard animateScale else { return 1.0 }
        
        // When at threshold, add a snappy pop animation (if enabled)
        if enablePop && progress >= GestureConstants.actionProgressThreshold {
            // Sharp, animated-style pop - grows larger for visual feedback
            // Spring animation handles the bounce
            return GestureConstants.popScale
        }
        
        // Below threshold: gradual scale from 1.0 to 1.15 as progress increases
        // Linear interpolation: scale = 1.0 + (progress / threshold) * 0.15
        let gradualGrowth = 1.0 + (progress / GestureConstants.actionProgressThreshold) * 0.15
        return min(gradualGrowth, 1.15)  // Cap at 1.15 before the pop
    }
    
    @ViewBuilder
    private func blurBackdropLayer(frameSize: CGFloat, blurRadius: CGFloat) -> some View {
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
    private func iconView(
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
                .modifier(IconBackgroundModifier(
                    showBackground: showBackground,
                    backgroundColor: customIcon?.backgroundColor,
                    frameSize: frameSize,
                    shadowRadius: customIcon?.shadowRadius
                ))
        } else {
            icon
                .padding(GestureConstants.smallIconSize)
                .modifier(IconBackgroundModifier(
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

