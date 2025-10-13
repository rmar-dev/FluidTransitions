import SwiftUI

// MARK: - Custom Gesture Icon

/// Configuration for a custom gesture indicator icon
public struct CustomGestureIcon: Sendable {
    /// The SF Symbol name for the custom icon
    public let iconName: String
    
    /// Custom alignment for the icon (overrides default edge-based alignment)
    public let alignment: Alignment?
    
    /// Custom offset for the icon (overrides default edge-based offset)
    public let offset: CGSize?
    
    /// Custom size for the icon (overrides default size)
    public let size: CGFloat?
    
    /// Custom color for the icon (overrides default white)
    public let color: Color?
    
    /// Custom background color (if nil, uses default material background)
    public let backgroundColor: Color?
    
    /// Whether to show the default circular background (default: true)
    public let showBackground: Bool
    
    /// Whether to animate scale with gesture progress (default: true)
    public let animateScale: Bool
    
    /// Whether to enable pop animation when reaching action threshold (default: true)
    public let enablePopAnimation: Bool
    
    /// Frame size for the icon container (width and height)
    public let frameSize: CGFloat?
    
    /// Shadow radius for the icon (if nil and showBackground is false, no shadow)
    public let shadowRadius: CGFloat?
    
    /// Whether to apply a blur backdrop layer behind the icon for better visibility (default: true)
    public let applyBlurBackdrop: Bool
    
    /// Blur radius for the backdrop layer (default: 10)
    public let blurRadius: CGFloat
    
    public init(
        iconName: String,
        alignment: Alignment? = nil,
        offset: CGSize? = nil,
        size: CGFloat? = nil,
        color: Color? = nil,
        backgroundColor: Color? = nil,
        showBackground: Bool = true,
        animateScale: Bool = true,
        enablePopAnimation: Bool = true,
        frameSize: CGFloat? = nil,
        shadowRadius: CGFloat? = nil,
        applyBlurBackdrop: Bool = true,
        blurRadius: CGFloat = GestureConstants.lightBlurRadius
    ) {
        self.iconName = iconName
        self.alignment = alignment
        self.offset = offset
        self.size = size
        self.color = color
        self.backgroundColor = backgroundColor
        self.showBackground = showBackground
        self.animateScale = animateScale
        self.enablePopAnimation = enablePopAnimation
        self.frameSize = frameSize
        self.shadowRadius = shadowRadius
        self.applyBlurBackdrop = applyBlurBackdrop
        self.blurRadius = blurRadius
    }
}


