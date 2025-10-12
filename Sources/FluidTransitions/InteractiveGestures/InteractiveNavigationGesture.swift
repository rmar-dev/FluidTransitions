import SwiftUI

// MARK: - Interactive Navigation Gesture

/// Navigation action triggered by gesture
public enum NavigationAction {
    case back
    case forward
}

/// Configuration for interactive navigation gestures
public struct InteractiveNavigationConfiguration {
    /// Whether to enable edge swipe gestures
    public let enableEdgeSwipe: Bool
    
    /// Edge inset for triggering swipe (in points)
    public let edgeInset: CGFloat
    
    /// Distance threshold for navigation (in points)
    public let navigationThreshold: CGFloat
    
    /// Velocity threshold for navigation (in points per second)
    public let velocityThreshold: CGFloat
    
    /// Whether to show visual feedback during drag
    public let showVisualFeedback: Bool
    
    /// Whether to hide the native navigation back button and use only API gestures
    public let overrideNativeBackButton: Bool
    
    /// Callback when back action is triggered
    public let onBack: (() -> Void)?
    
    /// Callback when forward action is triggered
    public let onForward: (() -> Void)?
    
    /// Creates a new interactive navigation configuration
    public init(
        enableEdgeSwipe: Bool = true,
        edgeInset: CGFloat = 20,
        navigationThreshold: CGFloat = 100,
        velocityThreshold: CGFloat = 400,
        showVisualFeedback: Bool = true,
        overrideNativeBackButton: Bool = false,
        onBack: (() -> Void)? = nil,
        onForward: (() -> Void)? = nil
    ) {
        self.enableEdgeSwipe = enableEdgeSwipe
        self.edgeInset = edgeInset
        self.navigationThreshold = navigationThreshold
        self.velocityThreshold = velocityThreshold
        self.showVisualFeedback = showVisualFeedback
        self.overrideNativeBackButton = overrideNativeBackButton
        self.onBack = onBack
        self.onForward = onForward
    }
    
    // MARK: - Presets
    
    /// Configuration for full-screen dismissal (replaces native back with custom dismissal)
    public static func fullScreenDismiss(onDismiss: @escaping () -> Void) -> InteractiveNavigationConfiguration {
        InteractiveNavigationConfiguration(
            enableEdgeSwipe: true,
            edgeInset: 30,
            navigationThreshold: 80,
            velocityThreshold: 300,
            showVisualFeedback: true,
            overrideNativeBackButton: true,
            onBack: onDismiss,
            onForward: nil
        )
    }
    
    /// Configuration for standard navigation (keeps native back button)
    public static func standardNavigation(
        onBack: (() -> Void)? = nil,
        onForward: (() -> Void)? = nil
    ) -> InteractiveNavigationConfiguration {
        InteractiveNavigationConfiguration(
            enableEdgeSwipe: true,
            edgeInset: 20,
            navigationThreshold: 100,
            velocityThreshold: 400,
            showVisualFeedback: true,
            overrideNativeBackButton: false,
            onBack: onBack,
            onForward: onForward
        )
    }
}

// MARK: - View Extension

public extension View {
    /// Adds interactive navigation gestures (back/forward)
    ///
    /// - Parameter configuration: Configuration for the gestures
    /// - Returns: A view with interactive navigation gestures
    func interactiveNavigation(
        configuration: InteractiveNavigationConfiguration
    ) -> some View {
        self.modifier(
            InteractiveNavigationModifier(
                configuration: configuration
            )
        )
    }
    
    /// Adds interactive navigation gestures with callbacks
    ///
    /// - Parameters:
    ///   - onBack: Callback when back gesture is triggered
    ///   - onForward: Callback when forward gesture is triggered
    /// - Returns: A view with interactive navigation gestures
    func interactiveNavigation(
        onBack: (() -> Void)? = nil,
        onForward: (() -> Void)? = nil
    ) -> some View {
        self.modifier(
            InteractiveNavigationModifier(
                configuration: InteractiveNavigationConfiguration(
                    onBack: onBack,
                    onForward: onForward
                )
            )
        )
    }
}

// MARK: - Interactive Navigation Modifier

struct InteractiveNavigationModifier: ViewModifier {
    let configuration: InteractiveNavigationConfiguration
    
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false
    @State private var dragStartLocation: CGPoint = .zero
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            content
                .navigationBarBackButtonHidden(configuration.overrideNativeBackButton)
                .offset(x: configuration.showVisualFeedback ? dragOffset * 0.3 : 0) // Parallax effect
                .simultaneousGesture(
                    DragGesture(minimumDistance: 10)
                        .onChanged { value in
                            handleDragChanged(value, geometry: geometry)
                        }
                        .onEnded { value in
                            handleDragEnded(value)
                        }
                )
                .overlay(alignment: .leading) {
                    if isDragging && dragOffset > 0 && configuration.showVisualFeedback {
                        // Back indicator
                        Image(systemName: "chevron.left")
                            .font(.title)
                            .foregroundStyle(.white)
                            .padding()
                            .background(Circle().fill(.blue).opacity(0.8))
                            .opacity(min(dragOffset / 100.0, 1.0))
                            .offset(x: min(dragOffset * 0.2, 50))
                            .transition(.opacity)
                    }
                }
                .overlay(alignment: .trailing) {
                    if isDragging && dragOffset < 0 && configuration.showVisualFeedback {
                        // Forward indicator
                        Image(systemName: "chevron.right")
                            .font(.title)
                            .foregroundStyle(.white)
                            .padding()
                            .background(Circle().fill(.blue).opacity(0.8))
                            .opacity(min(abs(dragOffset) / 100.0, 1.0))
                            .offset(x: max(dragOffset * 0.2, -50))
                            .transition(.opacity)
                    }
                }
        }
    }
    
    // MARK: - Gesture Handlers
    
    private func handleDragChanged(_ value: DragGesture.Value, geometry: GeometryProxy) {
        let startX = value.startLocation.x
        let translation = value.translation.width
        
        // Check if started from edge (for edge swipe)
        if configuration.enableEdgeSwipe {
            let isLeftEdge = startX < configuration.edgeInset
            let isRightEdge = startX > geometry.size.width - configuration.edgeInset
            
            // Left edge swipe → back
            if isLeftEdge && translation > 0 {
                isDragging = true
                dragOffset = translation
                return
            }
            
            // Right edge swipe → forward
            if isRightEdge && translation < 0 {
                isDragging = true
                dragOffset = translation
                return
            }
        }
        
        // Allow full-screen horizontal swipes if not edge-only
        if !configuration.enableEdgeSwipe {
            isDragging = true
            dragOffset = translation
        }
    }
    
    private func handleDragEnded(_ value: DragGesture.Value) {
        isDragging = false
        
        let translation = value.translation.width
        let predictedEnd = value.predictedEndTranslation.width
        let velocity = predictedEnd - translation
        
        // Determine action based on direction
        if translation > 0 {
            // Right swipe (back)
            if translation > configuration.navigationThreshold || velocity > configuration.velocityThreshold {
                triggerBack()
            } else {
                springBack()
            }
        } else {
            // Left swipe (forward)
            if abs(translation) > configuration.navigationThreshold || abs(velocity) > configuration.velocityThreshold {
                triggerForward()
            } else {
                springBack()
            }
        }
    }
    
    private func triggerBack() {
        withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
            dragOffset = 0
        }
        configuration.onBack?()
    }
    
    private func triggerForward() {
        withAnimation(.spring(duration: 0.3, bounce: 0.2)) {
            dragOffset = 0
        }
        configuration.onForward?()
    }
    
    private func springBack() {
        withAnimation(.spring(duration: 0.3, bounce: 0.3)) {
            dragOffset = 0
        }
    }
}
