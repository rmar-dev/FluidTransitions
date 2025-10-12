import SwiftUI

// MARK: - Gesture Icon Position

/// Stores the absolute screen position and size of a gesture icon
public struct GestureIconPosition: Equatable {
    /// The absolute frame in global coordinates
    public let frame: CGRect
    
    /// The icon name to display
    public let iconName: String
    
    /// The icon color
    public let color: Color
    
    /// The background color
    public let backgroundColor: Color
    
    /// The frame size (width/height)
    public let frameSize: CGFloat
    
    /// The shadow radius
    public let shadowRadius: CGFloat
    
    public init(
        frame: CGRect,
        iconName: String,
        color: Color = .white,
        backgroundColor: Color,
        frameSize: CGFloat = GestureConstants.iconFrameSize,
        shadowRadius: CGFloat = GestureConstants.standardShadowRadius
    ) {
        self.frame = frame
        self.iconName = iconName
        self.color = color
        self.backgroundColor = backgroundColor
        self.frameSize = frameSize
        self.shadowRadius = shadowRadius
    }
}

// MARK: - Preference Key

public struct GestureIconPositionKey: PreferenceKey {
    public static var defaultValue: [String: GestureIconPosition] = [:]
    
    public static func reduce(value: inout [String: GestureIconPosition], nextValue: () -> [String: GestureIconPosition]) {
        value.merge(nextValue()) { _, new in new }
    }
}

// MARK: - View Extension

public extension View {
    /// Captures the position of a button to be used as a gesture icon position
    /// - Parameters:
    ///   - id: Unique identifier for this button
    ///   - iconName: The SF Symbol name
    ///   - color: The icon color
    ///   - backgroundColor: The background color
    ///   - frameSize: The frame size (default: 44)
    ///   - shadowRadius: The shadow radius (default: 4)
    func captureGestureIconPosition(
        id: String,
        iconName: String,
        color: Color = .white,
        backgroundColor: Color,
        frameSize: CGFloat = GestureConstants.iconFrameSize,
        shadowRadius: CGFloat = GestureConstants.standardShadowRadius
    ) -> some View {
        self.background(
            GeometryReader { geometry in
                let frame = geometry.frame(in: .global)
                let _ = FTLogger.debug("Captured icon position", context: [
                    "id": id,
                    "icon": iconName,
                    "frame.origin.x": frame.origin.x,
                    "frame.origin.y": frame.origin.y,
                    "frame.width": frame.width,
                    "frame.height": frame.height,
                    "frame.midX": frame.midX,
                    "frame.midY": frame.midY
                ])
                Color.clear.preference(
                    key: GestureIconPositionKey.self,
                    value: [
                        id: GestureIconPosition(
                            frame: frame,
                            iconName: iconName,
                            color: color,
                            backgroundColor: backgroundColor,
                            frameSize: frameSize,
                            shadowRadius: shadowRadius
                        )
                    ]
                )
            }
        )
    }
}

// MARK: - Custom Gesture Icon from Position

public extension CustomGestureIcon {
    /// Creates a custom gesture icon from a captured position
    static func from(position: GestureIconPosition, in geometry: GeometryProxy) -> CustomGestureIcon {
        // Get the gesture container's frame in global coordinates
        let containerGlobalFrame = geometry.frame(in: .global)
        
        // Calculate the center of the button in GLOBAL coordinates
        let buttonGlobalCenter = CGPoint(
            x: position.frame.midX,
            y: position.frame.midY
        )
        
        // Convert button position to CONTAINER-RELATIVE coordinates
        let buttonCenter = CGPoint(
            x: buttonGlobalCenter.x - containerGlobalFrame.minX,
            y: buttonGlobalCenter.y - containerGlobalFrame.minY
        )
        
        // Get the size of the gesture container
        let containerSize = geometry.size
        
        FTLogger.debug("Converting position to custom icon", context: [
            "iconName": position.iconName,
            "buttonGlobalCenter.x": buttonGlobalCenter.x,
            "buttonGlobalCenter.y": buttonGlobalCenter.y,
            "containerGlobalFrame.minX": containerGlobalFrame.minX,
            "containerGlobalFrame.minY": containerGlobalFrame.minY,
            "buttonRelativeCenter.x": buttonCenter.x,
            "buttonRelativeCenter.y": buttonCenter.y,
            "containerSize.width": containerSize.width,
            "containerSize.height": containerSize.height
        ])
        
        // Calculate alignment based on position
        let alignment: Alignment
        let offset: CGSize
        
        // Half icon size - to center the icon at the button center
        let halfSize = position.frameSize / GestureConstants.offsetDivisor
        
        // No shadow compensation needed
        let shadowCompensation: CGFloat = 0
        
        // Determine which edge/corner the button is closest to
        let horizontalThird = containerSize.width / GestureConstants.horizontalRegionDivisor
        let verticalThird = containerSize.height / GestureConstants.horizontalRegionDivisor
        let isLeft = buttonCenter.x < horizontalThird
        let isRight = buttonCenter.x > containerSize.width - horizontalThird
        let isTop = buttonCenter.y < verticalThird
        let isBottom = buttonCenter.y > containerSize.height - verticalThird
        
        if isTop && isLeft {
            alignment = .topLeading
            // Icon's top-left corner at (buttonCenter - halfSize) centers the icon
            offset = CGSize(width: buttonCenter.x - halfSize, height: buttonCenter.y - halfSize + shadowCompensation)
        } else if isTop && isRight {
            alignment = .topTrailing
            // Icon's top-right corner at (buttonCenter + halfSize) from right edge centers the icon
            offset = CGSize(width: buttonCenter.x + halfSize - containerSize.width, height: buttonCenter.y - halfSize + shadowCompensation)
        } else if isBottom && isLeft {
            alignment = .bottomLeading
            // Icon's bottom-left corner at (buttonCenter - halfSize, buttonCenter + halfSize) centers the icon
            offset = CGSize(width: buttonCenter.x - halfSize, height: buttonCenter.y + halfSize - containerSize.height + shadowCompensation)
        } else if isBottom && isRight {
            alignment = .bottomTrailing
            // Icon's bottom-right corner at (buttonCenter + halfSize) centers the icon
            offset = CGSize(width: buttonCenter.x + halfSize - containerSize.width, height: buttonCenter.y + halfSize - containerSize.height + shadowCompensation)
        } else if isTop {
            alignment = .top
            // Icon's top edge at (buttonCenter.y - halfSize) centers vertically
            offset = CGSize(width: buttonCenter.x - containerSize.width / GestureConstants.offsetDivisor, height: buttonCenter.y - halfSize + shadowCompensation)
        } else if isBottom {
            alignment = .bottom
            // Icon's bottom edge at (buttonCenter.y + halfSize) centers vertically
            offset = CGSize(width: buttonCenter.x - containerSize.width / GestureConstants.offsetDivisor, height: buttonCenter.y + halfSize - containerSize.height + shadowCompensation)
        } else if isLeft {
            alignment = .leading
            // Icon's left edge at (buttonCenter.x - halfSize) centers horizontally
            offset = CGSize(width: buttonCenter.x - halfSize, height: buttonCenter.y - containerSize.height / GestureConstants.offsetDivisor + shadowCompensation)
        } else if isRight {
            alignment = .trailing
            // Icon's right edge at (buttonCenter.x + halfSize) centers horizontally
            offset = CGSize(width: buttonCenter.x + halfSize - containerSize.width, height: buttonCenter.y - containerSize.height / GestureConstants.offsetDivisor + shadowCompensation)
        } else {
            alignment = .center
            offset = CGSize(width: buttonCenter.x - containerSize.width / GestureConstants.offsetDivisor, height: buttonCenter.y - containerSize.height / GestureConstants.offsetDivisor + shadowCompensation)
        }
        
        FTLogger.debug("Calculated alignment and offset", context: [
            "iconName": position.iconName,
            "alignment": String(describing: alignment),
            "offset.width": offset.width,
            "offset.height": offset.height,
            "halfSize": halfSize,
            "shadowCompensation": shadowCompensation,
            "isLeft": isLeft,
            "isRight": isRight,
            "isTop": isTop,
            "isBottom": isBottom
        ])
        
        return CustomGestureIcon(
            iconName: position.iconName,
            alignment: alignment,
            offset: offset,
            size: GestureConstants.smallIconSize,
            color: position.color,
            backgroundColor: position.backgroundColor,
            showBackground: true,
            animateScale: true,  // Must be true for pop animation to work
            enablePopAnimation: true,  // Enable pop animation by default
            frameSize: position.frameSize,
            shadowRadius: 0,  // No shadow needed
            applyBlurBackdrop: false,  // Test without blur backdrop
            blurRadius: 0
        )
    }
}

