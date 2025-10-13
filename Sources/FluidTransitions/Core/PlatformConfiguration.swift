import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Platform Configuration

/// Platform-specific configuration values for gestures and transitions
public struct PlatformConfiguration {
    
    // MARK: - Device Detection
    
    /// Whether the current device is an iPad
    public static var isIPad: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .pad
        #else
        return false
        #endif
    }
    
    /// Whether the current device is an iPhone
    public static var isIPhone: Bool {
        #if os(iOS)
        return UIDevice.current.userInterfaceIdiom == .phone
        #else
        return false
        #endif
    }
    
    /// Whether the current device supports multitasking (iPad)
    public static var supportsMultitasking: Bool {
        #if os(iOS)
        return isIPad
        #else
        return false
        #endif
    }
    
    // MARK: - Edge Insets
    
    /// Recommended edge inset for left edge gestures
    /// - iPad: Larger to avoid conflicts with multitasking gestures
    /// - iPhone: Standard iOS value
    public static var leftEdgeInset: CGFloat {
        isIPad ? 70.0 : 50.0
    }
    
    /// Recommended edge inset for right edge gestures
    /// - iPad: Larger to avoid conflicts with system gestures
    /// - iPhone: Standard value
    public static var rightEdgeInset: CGFloat {
        isIPad ? 80.0 : 60.0
    }
    
    /// Recommended edge inset for top edge gestures
    public static var topEdgeInset: CGFloat {
        isIPad ? 60.0 : 50.0
    }
    
    /// Recommended edge inset for bottom edge gestures
    /// - iPad: Larger to account for dock
    /// - iPhone: Standard value with consideration for home indicator
    public static var bottomEdgeInset: CGFloat {
        isIPad ? 60.0 : 40.0
    }
    
    // MARK: - Activation Thresholds
    
    /// Distance threshold for gesture activation
    /// - iPad: Larger due to bigger screen
    /// - iPhone: Standard value
    public static var activationThreshold: CGFloat {
        isIPad ? 120.0 : 100.0
    }
    
    /// Velocity threshold for fast gesture recognition
    public static var velocityThreshold: CGFloat {
        isIPad ? 600.0 : 500.0
    }
    
    // MARK: - Animation Timing
    
    /// Standard animation duration for gesture-triggered transitions
    public static var animationDuration: TimeInterval {
        0.3
    }
    
    /// Spring animation response time
    public static var springResponse: TimeInterval {
        0.3
    }
    
    /// Spring animation damping fraction
    public static var springDamping: CGFloat {
        0.8
    }
    
    // MARK: - Safe Area
    
    /// Safe area insets for the current device
    public static var safeAreaInsets: EdgeInsets {
        #if os(iOS)
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
        
        let insets = window?.safeAreaInsets ?? .zero
        return EdgeInsets(
            top: insets.top,
            leading: insets.left,
            bottom: insets.bottom,
            trailing: insets.right
        )
        #else
        return EdgeInsets()
        #endif
    }
    
    /// Whether the device has a home indicator (notched devices)
    public static var hasHomeIndicator: Bool {
        #if os(iOS)
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
        
        return (window?.safeAreaInsets.bottom ?? 0) > 20
        #else
        return false
        #endif
    }
    
    // MARK: - Screen Size
    
    /// Current screen size
    public static var screenSize: CGSize {
        #if os(iOS)
        return UIScreen.main.bounds.size
        #else
        return .zero
        #endif
    }
    
    /// Whether the device is in landscape orientation
    public static var isLandscape: Bool {
        #if os(iOS)
        let orientation = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.interfaceOrientation
        
        return orientation?.isLandscape ?? false
        #else
        return false
        #endif
    }
    
    // MARK: - Gesture Configuration
    
    /// Returns platform-optimized edge gesture action for left edge
    public static func leftEdgeAction(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .leftToRight,
            edgeInset: leftEdgeInset,
            activationThreshold: activationThreshold,
            applyProgressiveBlur: false,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Returns platform-optimized edge gesture action for right edge
    public static func rightEdgeAction(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .rightToLeft,
            edgeInset: rightEdgeInset,
            activationThreshold: activationThreshold,
            applyProgressiveBlur: true,
            maxBlurRadius: 25,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Returns platform-optimized edge gesture action for top edge
    public static func topEdgeAction(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .topDown,
            edgeInset: topEdgeInset,
            activationThreshold: activationThreshold,
            applyProgressiveBlur: false,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
    
    /// Returns platform-optimized edge gesture action for bottom edge
    public static func bottomEdgeAction(
        onActivate: @escaping @Sendable () -> Void
    ) -> EdgeGestureAction {
        EdgeGestureAction(
            direction: .bottomUp,
            edgeInset: bottomEdgeInset,
            activationThreshold: activationThreshold,
            applyProgressiveBlur: false,
            enableHapticFeedback: true,
            onActivate: onActivate
        )
    }
}

// MARK: - Platform-Aware Edge Gestures Extension

public extension View {
    /// Adds platform-optimized edge gestures
    ///
    /// Automatically adjusts edge insets and thresholds based on device type (iPhone/iPad)
    ///
    /// - Parameter actions: Array of gesture directions and handlers
    /// - Returns: A view with platform-optimized edge gestures
    func platformAwareEdgeGestures(
        actions: [(edge: EdgeGestureDirection, onActivate: @Sendable () -> Void)]
    ) -> some View {
        self.interactiveEdgeGestures(
            actions: actions.map { action in
                switch action.edge {
                case .leftToRight:
                    return PlatformConfiguration.leftEdgeAction(onActivate: action.onActivate)
                case .rightToLeft:
                    return PlatformConfiguration.rightEdgeAction(onActivate: action.onActivate)
                case .topDown:
                    return PlatformConfiguration.topEdgeAction(onActivate: action.onActivate)
                case .bottomUp:
                    return PlatformConfiguration.bottomEdgeAction(onActivate: action.onActivate)
                }
            }
        )
    }
}

// MARK: - Debug Information

#if DEBUG
public extension PlatformConfiguration {
    /// Returns debug information about the current platform
    static var debugInfo: String {
        """
        Platform Configuration:
        - Device: \(isIPad ? "iPad" : "iPhone")
        - Screen Size: \(screenSize)
        - Landscape: \(isLandscape)
        - Home Indicator: \(hasHomeIndicator)
        - Multitasking: \(supportsMultitasking)
        
        Edge Insets:
        - Left: \(leftEdgeInset)pt
        - Right: \(rightEdgeInset)pt
        - Top: \(topEdgeInset)pt
        - Bottom: \(bottomEdgeInset)pt
        
        Thresholds:
        - Activation: \(activationThreshold)pt
        - Velocity: \(velocityThreshold)pt/s
        
        Safe Area:
        - Top: \(safeAreaInsets.top)pt
        - Bottom: \(safeAreaInsets.bottom)pt
        - Leading: \(safeAreaInsets.leading)pt
        - Trailing: \(safeAreaInsets.trailing)pt
        """
    }
}
#endif



