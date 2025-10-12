import SwiftUI

// MARK: - Interactive Dismiss Gesture

/// Direction for interactive dismissal
public enum DismissDirection: Sendable {
    case down
    case left
    case right
    case up
}

/// Configuration for interactive dismiss gesture
public struct InteractiveDismissConfiguration {
    /// The direction to swipe for dismissal
    public let direction: DismissDirection
    
    /// Distance threshold for dismissal (in points)
    public let dismissThreshold: CGFloat
    
    /// Velocity threshold for dismissal (in points per second)
    public let velocityThreshold: CGFloat
    
    /// Whether to show visual feedback during drag
    public let showVisualFeedback: Bool
    
    /// Whether to dim the background during drag
    public let dimBackground: Bool
    
    /// Callback when dismissed
    public let onDismiss: (() -> Void)?
    
    /// Creates a new interactive dismiss configuration
    public init(
        direction: DismissDirection = .down,
        dismissThreshold: CGFloat = 200,
        velocityThreshold: CGFloat = 500,
        showVisualFeedback: Bool = true,
        dimBackground: Bool = true,
        onDismiss: (() -> Void)? = nil
    ) {
        self.direction = direction
        self.dismissThreshold = dismissThreshold
        self.velocityThreshold = velocityThreshold
        self.showVisualFeedback = showVisualFeedback
        self.dimBackground = dimBackground
        self.onDismiss = onDismiss
    }
}

// MARK: - View Extension

public extension View {
    /// Adds interactive dismiss gesture to the view
    ///
    /// - Parameters:
    ///   - isPresented: Binding to the presentation state
    ///   - configuration: Configuration for the gesture
    /// - Returns: A view with interactive dismiss gesture
    func interactiveDismiss(
        isPresented: Binding<Bool>,
        configuration: InteractiveDismissConfiguration = InteractiveDismissConfiguration()
    ) -> some View {
        self.modifier(
            InteractiveDismissModifier(
                isPresented: isPresented,
                configuration: configuration
            )
        )
    }
    
    /// Adds interactive dismiss gesture with custom direction
    ///
    /// - Parameters:
    ///   - isPresented: Binding to the presentation state
    ///   - direction: Direction to swipe for dismissal
    ///   - onDismiss: Callback when dismissed
    /// - Returns: A view with interactive dismiss gesture
    func interactiveDismiss(
        isPresented: Binding<Bool>,
        direction: DismissDirection = .down,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        self.modifier(
            InteractiveDismissModifier(
                isPresented: isPresented,
                configuration: InteractiveDismissConfiguration(
                    direction: direction,
                    onDismiss: onDismiss
                )
            )
        )
    }
}

// MARK: - Interactive Dismiss Modifier

struct InteractiveDismissModifier: ViewModifier {
    @Binding var isPresented: Bool
    let configuration: InteractiveDismissConfiguration
    
    @State private var dragOffset: CGSize = .zero
    @State private var isDragging = false
    
    func body(content: Content) -> some View {
        content
            .offset(gestureOffset)
            .scaleEffect(configuration.showVisualFeedback ? scaleEffect : 1.0)
            .simultaneousGesture(
                isPresented ?
                DragGesture(minimumDistance: 10)
                    .onChanged { value in
                        handleDragChanged(value)
                    }
                    .onEnded { value in
                        handleDragEnded(value)
                    }
                : nil
            )
    }
    
    // MARK: - Gesture Handlers
    
    private func handleDragChanged(_ value: DragGesture.Value) {
        let translation = value.translation
        
        switch configuration.direction {
        case .down:
            // Only allow downward drags
            if translation.height > 0 {
                isDragging = true
                dragOffset = CGSize(width: 0, height: translation.height)
            }
            
        case .up:
            // Only allow upward drags
            if translation.height < 0 {
                isDragging = true
                dragOffset = CGSize(width: 0, height: translation.height)
            }
            
        case .left:
            // Only allow leftward drags
            if translation.width < 0 {
                isDragging = true
                dragOffset = CGSize(width: translation.width, height: 0)
            }
            
        case .right:
            // Only allow rightward drags
            if translation.width > 0 {
                isDragging = true
                dragOffset = CGSize(width: translation.width, height: 0)
            }
        }
    }
    
    private func handleDragEnded(_ value: DragGesture.Value) {
        isDragging = false
        
        let translation = value.translation
        let predictedEnd = value.predictedEndTranslation
        
        let dragDistance: CGFloat
        let dragVelocity: CGFloat
        
        switch configuration.direction {
        case .down:
            dragDistance = translation.height
            dragVelocity = predictedEnd.height - translation.height
            
        case .up:
            dragDistance = abs(translation.height)
            dragVelocity = abs(predictedEnd.height - translation.height)
            
        case .left:
            dragDistance = abs(translation.width)
            dragVelocity = abs(predictedEnd.width - translation.width)
            
        case .right:
            dragDistance = translation.width
            dragVelocity = predictedEnd.width - translation.width
        }
        
        // Dismiss if dragged far enough or with sufficient velocity
        if dragDistance > configuration.dismissThreshold || dragVelocity > configuration.velocityThreshold {
            dismiss()
        } else {
            // Spring back
            withAnimation(.spring(duration: 0.3, bounce: 0.3)) {
                dragOffset = .zero
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.spring(duration: 0.3, bounce: 0.3)) {
            isPresented = false
            dragOffset = .zero
        }
        configuration.onDismiss?()
    }
    
    // MARK: - Visual Feedback
    
    private var gestureOffset: CGSize {
        dragOffset
    }
    
    private var dragProgress: CGFloat {
        switch configuration.direction {
        case .down, .right:
            return min(max(dragOffset.height, dragOffset.width) / 300, 1.0)
        case .up, .left:
            return min(abs(min(dragOffset.height, dragOffset.width)) / 300, 1.0)
        }
    }
    
    private var scaleEffect: CGFloat {
        1.0 - (dragProgress * 0.1) // Scale down slightly as dragging
    }
}

// MARK: - Background Dim Modifier

public extension View {
    /// Adds background dimming based on drag progress
    ///
    /// - Parameters:
    ///   - isPresented: Whether the view is presented
    ///   - dragProgress: Progress of the drag (0.0 - 1.0)
    ///   - maxOpacity: Maximum background opacity
    /// - Returns: A view with background dimming
    func backgroundDim(
        isPresented: Bool,
        dragProgress: CGFloat = 0,
        maxOpacity: Double = 0.5
    ) -> some View {
        ZStack {
            if isPresented {
                Color.black
                    .opacity((1.0 - dragProgress) * maxOpacity)
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
            self
        }
    }
}


