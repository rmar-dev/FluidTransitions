import Foundation

#if canImport(UIKit)
import UIKit

// MARK: - Haptic Feedback Manager (UIKit)

/// Manages haptic feedback for gesture interactions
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
        let thresholds: [CGFloat] = [
            GestureConstants.hapticThreshold25,
            GestureConstants.hapticThreshold50,
            GestureConstants.hapticThreshold75,
            GestureConstants.hapticThresholdComplete
        ]
        
        for threshold in thresholds {
            if progress >= threshold && lastFeedbackProgress < threshold {
                Task { @MainActor in
                    if threshold == GestureConstants.hapticThresholdComplete {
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

// MARK: - Haptic Feedback Manager (Non-UIKit)

/// Fallback for platforms without UIKit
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


