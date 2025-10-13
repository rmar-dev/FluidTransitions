# Custom Gesture Icons Feature

## Overview

Implemented customizable gesture indicator icons for edge gestures, allowing developers to replace default chevron arrows with custom icons that match their app's UI elements. Icons can be fully customized with exact color, size, position, background, shadow, blur backdrop, and scale animation control.

## What Was Changed

### 1. New `CustomGestureIcon` Struct

Added a new configuration struct in `InteractiveEdgeGestures.swift`:

```swift
public struct CustomGestureIcon: Sendable {
    public let iconName: String              // SF Symbol name
    public let alignment: Alignment?         // Custom position
    public let offset: CGSize?               // Fine-tune position
    public let size: CGFloat?                // Icon size
    public let color: Color?                 // Icon color
    public let backgroundColor: Color?       // Background color
    public let showBackground: Bool          // Show circular background (default: true)
    public let animateScale: Bool            // Animate scale with gesture (default: true)
    public let frameSize: CGFloat?           // Frame size (width/height)
    public let shadowRadius: CGFloat?        // Shadow radius
    public let applyBlurBackdrop: Bool       // Apply blur backdrop (default: true)
    public let blurRadius: CGFloat           // Blur radius (default: 10)
}
```

### 2. Updated `EdgeGestureAction`

- Added `customIcon: CustomGestureIcon?` property
- Updated initializer to accept custom icon configuration
- Modified `settingsFromRight` preset to support custom icons

### 3. Updated Gesture Indicators

Modified `gestureIndicator` methods in:
- `InteractiveEdgeGestures.swift`
- `EdgeGestureProxy.swift`

These now check for custom icon configuration and use it when provided, falling back to default chevron arrows.

### 4. Updated `SmartEdgeGestureAction`

- Added `customIcon` property
- Updated initializer
- Modified `rightEdge` convenience method to accept custom icons
- Updated the modifier to pass custom icons through to underlying edge gestures

### 5. Demo Implementation

Updated `SmartGesturesDemo.swift` to showcase the feature:
- Added a visible settings button (gear icon) in the top-right corner
- Configured the right-edge gesture to use the same gear icon
- Icon appears at the same position as the button during the swipe gesture

## Usage Examples

### Basic Custom Icon

```swift
EdgeGestureAction(
    direction: .rightToLeft,
    customIcon: CustomGestureIcon(
        iconName: "gearshape.fill"
    )
) {
    showSettings = true
}
```

### Matching Button Position and Style Exactly

```swift
// Settings button in UI
Button {
    showSettings = true
} label: {
    Image(systemName: "gearshape.fill")
        .font(.title2)
        .foregroundStyle(.white)
        .frame(width: 44, height: 44)
        .background(Color.purple.gradient)
        .clipShape(Circle())
        .shadow(radius: 4)
}

// Gesture with EXACT matching
.rightEdge(
    accessibilityLabel: "Open settings",
    customIcon: CustomGestureIcon(
        iconName: "gearshape.fill",          // Same icon
        alignment: .topTrailing,             // Same position
        offset: CGSize(width: -38, height: 38), // Match button location
        size: 20,                            // Match icon size
        color: .white,                       // Match icon color
        backgroundColor: .purple,            // Match background color
        showBackground: true,                // Show background
        animateScale: false,                 // NO scale animation - stays fixed
        frameSize: 44,                       // Match button frame
        shadowRadius: 4,                     // Match shadow
        applyBlurBackdrop: true,             // Add blur for better visibility
        blurRadius: 10                       // Blur radius
    )
) {
    showSettings = true
}
```

### Using with Presets

```swift
EdgeGestureAction.settingsFromRight(
    customIcon: CustomGestureIcon(
        iconName: "gearshape.fill"
    )
) {
    showSettings = true
}
```

## Benefits

1. **Visual Consistency**: Gesture icons can match existing UI buttons exactly
2. **Better UX**: Users see the same icon during gesture as on the button
3. **Flexibility**: Works with any SF Symbol
4. **Backward Compatible**: Default behavior unchanged when `customIcon` is nil
5. **Position Control**: Full control over icon position, size, and alignment
6. **Complete Styling**: Match colors, backgrounds, shadows, and animations
7. **Enhanced Visibility**: Blur backdrop layer ensures icon is always visible
8. **Performance**: Fixed size icons (animateScale: false) reduce animation overhead

## Default Behavior

When `customIcon` is `nil` (default):
- Left-to-right gesture: `chevron.right`
- Right-to-left gesture: `chevron.left`
- Top-down gesture: `chevron.down`
- Bottom-up gesture: `chevron.up`
- Scale animation: Enabled (grows with gesture progress)
- Blur backdrop: Enabled with 10pt radius
- Background: Material background with border
- Color: White

## Key Features

### Blur Backdrop Layer

The blur backdrop (enabled by default) creates a semi-transparent, blurred layer behind the icon that:
- Ensures icon visibility against any background
- Adapts to the icon's frame size automatically
- Uses `.ultraThinMaterial` for native iOS look
- Can be disabled with `applyBlurBackdrop: false`
- Blur radius is configurable (default: 10pt)

### Scale Animation Control

Set `animateScale: false` to keep icons at fixed size:
- Perfect for matching button positions exactly
- Reduces animation complexity
- Better performance for complex icons
- Icon only fades in/out with gesture progress

### Custom Backgrounds

Three background modes:
1. **Custom Color**: Set `backgroundColor` to match your button's color
2. **Material Background**: Default elegant blurred material look
3. **No Background**: Set `showBackground: false` for icon-only display

## Files Modified

### Framework Files
- `Sources/FluidTransitions/InteractiveGestures/InteractiveEdgeGestures.swift`
- `Sources/FluidTransitions/InteractiveGestures/EdgeGestureProxy.swift`
- `Sources/FluidTransitions/InteractiveGestures/SmartEdgeGestures.swift`

### Demo App Files
- `DemoApp/DemoApp/Demos/GestureDemo/SmartGesturesDemo.swift`
- `DemoApp/DemoApp/Demos/GestureDemo/Components/MainGestureView.swift`

### Documentation
- `Documentation/InteractiveGestures.md` (added comprehensive custom icon section)

## Testing

To test the feature:
1. Run the DemoApp
2. Navigate to "Smart Edge Gestures"
3. Swipe from the right edge
4. Observe the gear icon appearing at the settings button position instead of a generic chevron

## Future Enhancements

Potential improvements:
- Support for custom views instead of just SF Symbols
- Animation customization for icon appearance
- Icon rotation based on gesture direction
- Dynamic icon changes based on gesture progress

