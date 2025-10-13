# Native Gestures Behavior

## Overview

FluidTransitions now implements gesture handling that closely mimics iOS native swipe-back behavior, ensuring proper priority and coexistence with ScrollViews, Lists, and other interactive content.

## Key Features

### 1. Simultaneous Gesture Recognition

All gesture recognizers now use `.simultaneousGesture()` instead of `.gesture()`:
- **Before**: Gestures would block underlying views from receiving events
- **After**: Gestures compete fairly with ScrollViews and other interactive elements

### 2. Directional Priority Detection

The system now uses angle-based detection to determine gesture intent:

```swift
// Horizontal gestures (left/right swipes)
// Only claimed if angle is within ±35° of horizontal
absAngle < 35° || absAngle > 145°

// Vertical gestures (up/down swipes)  
// Only claimed if angle is within ±35° of vertical
absAngle between 55° and 125°
```

This ensures:
- **Horizontal edge swipes** don't interfere with vertical scrolling
- **Vertical edge swipes** don't interfere with horizontal scrolling
- ScrollViews maintain their natural behavior

### 3. Gesture Competition Flow

1. **Initial Touch**: All gestures receive the touch event simultaneously
2. **Movement Detection**: Wait for 10pt of movement before determining direction
3. **Angle Calculation**: Calculate the angle of movement
4. **Priority Decision**: 
   - If angle matches gesture direction → claim the gesture
   - If angle doesn't match → release the gesture to other handlers
5. **Gesture Execution**: Once claimed, the gesture takes over

### 4. Edge Detection

Gestures only activate from designated edges:

| Gesture Direction | Edge Inset | Activation Zone |
|------------------|------------|-----------------|
| Left to Right    | 50pt       | Left edge       |
| Right to Left    | 60pt       | Right edge      |
| Top Down         | 50pt       | Top edge        |
| Bottom Up        | 40pt       | Bottom edge     |

## Implementation Details

### Modified Files

1. **EdgeGestureProxy.swift**
   - Added `hasClaimedGesture` state flag
   - Added `initialTranslation` tracking
   - Added `shouldClaimGesture()` directional detection
   - Added `calculateAngle()` helper method
   - Changed `.gesture()` to `.simultaneousGesture()`

2. **InteractiveEdgeGestures.swift**
   - Same improvements as EdgeGestureProxy
   - Maintains progressive blur/scale effects
   - Compatible with matched transitions

3. **InteractiveNavigationGesture.swift**
   - Changed `.gesture()` to `.simultaneousGesture()`
   - Maintains native-like parallax effects

4. **InteractiveDismissGesture.swift**
   - Changed `.gesture()` to `.simultaneousGesture()`
   - Maintains dismiss animations

## Behavior Examples

### Scenario 1: Swipe-Back with Vertical ScrollView

```swift
NavigationStack {
    ScrollView {
        // Content
    }
    .automaticBackNavigation()
}
```

**User swipes diagonally from left edge:**
- If angle < 35° (mostly horizontal) → Back gesture activates
- If angle > 35° (diagonal/vertical) → ScrollView scrolls normally

### Scenario 2: Settings Sheet with List

```swift
ContentView()
    .edgeGestureProxy(actions: [
        .settingsFromRight { showSettings = true }
    ])
```

**User interacts with List:**
- Tap → List item responds
- Vertical swipe → List scrolls
- Horizontal swipe from right edge → Settings opens
- Diagonal swipe → List scrolls (gesture not claimed)

### Scenario 3: Photo Gallery Grid

```swift
GridView()
    .interactiveEdgeGestures(actions: [
        .nativeBackNavigation { dismiss() }
    ])
```

**User scrolls gallery:**
- Vertical scroll in middle → Grid scrolls
- Horizontal swipe from left edge → Back navigation
- Pinch/zoom → Grid handles normally

## Technical Details

### Angle Calculation

```swift
private func calculateAngle(translation: CGSize) -> CGFloat {
    let radians = atan2(translation.height, translation.width)
    let degrees = radians * 180 / .pi
    return degrees
}
```

Angles:
- 0° = Right
- 90° = Down
- 180° = Left  
- 270° / -90° = Up

### Directional Thresholds

Native iOS uses approximately 30-35° for swipe-back gesture recognition. We've implemented the same:

```swift
let horizontalThreshold: CGFloat = 35.0
let verticalThreshold: CGFloat = 35.0
```

These can be adjusted per-action if needed.

## Best Practices

### 1. Use Appropriate Edge Insets

- **Back navigation**: 20-50pt (standard iOS behavior)
- **Settings/drawer**: 60-80pt (prevent accidental activation)
- **Pull actions**: 40-50pt (comfortable reach)

### 2. Respect ScrollView Boundaries

The gesture system automatically respects ScrollViews. No special configuration needed.

### 3. Test Diagonal Swipes

Always test with diagonal swipes to ensure proper gesture competition:
- Start from edge
- Swipe at 45° angle
- Verify correct handler wins

### 4. Visual Feedback

Provide clear visual feedback when gesture is claimed:
- Progress indicators
- Blur/fade effects
- Haptic feedback at thresholds

## Migration Guide

### Old Code (Blocking)

```swift
.gesture(
    DragGesture()
        .onChanged { /* ... */ }
)
```

### New Code (Cooperative)

```swift
.simultaneousGesture(
    DragGesture()
        .onChanged { value in
            if shouldClaimGesture(direction, translation: value.translation) {
                // Handle gesture
            }
        }
)
```

## Performance Notes

- Angle calculation is performed only after 10pt movement threshold
- Gesture claiming happens once per gesture session
- No performance impact on scrolling or other interactions
- Negligible CPU overhead for angle calculations

## Future Improvements

Potential enhancements:
1. Dynamic threshold adjustment based on device size
2. Per-action customizable angle thresholds
3. Machine learning for user gesture patterns
4. Accessibility mode with relaxed thresholds

## References

- UIScreenEdgePanGestureRecognizer behavior
- iOS native navigation gestures
- SwiftUI gesture composition
- Human Interface Guidelines - Gestures



