# Interactive Gestures

FluidTransitions provides a powerful global gesture system that brings native iOS-style interactions to your custom transitions. These gestures work seamlessly with matched geometry effects and provide the familiar feel users expect from system apps.

## Overview

The interactive gesture system includes:

1. **Interactive Dismiss Gestures** - Swipe to dismiss modals and full-screen presentations
2. **Interactive Navigation Gestures** - Edge swipes for back/forward navigation

All gestures feature:
- ✅ Native iOS feel and physics
- ✅ Smooth spring animations
- ✅ Visual feedback during interaction
- ✅ Velocity-based gesture recognition
- ✅ Configurable thresholds and behaviors

---

## Interactive Dismiss Gestures

### Basic Usage

```swift
struct ContentView: View {
    @State private var isPresented = false
    
    var body: some View {
        DetailView()
            .interactiveDismiss(
                isPresented: $isPresented,
                direction: .down
            )
    }
}
```

### Directions

Dismiss gestures support four directions:

```swift
// Swipe down (default, like iOS sheets)
.interactiveDismiss(isPresented: $isPresented, direction: .down)

// Swipe up
.interactiveDismiss(isPresented: $isPresented, direction: .up)

// Swipe left
.interactiveDismiss(isPresented: $isPresented, direction: .left)

// Swipe right
.interactiveDismiss(isPresented: $isPresented, direction: .right)
```

### Full Configuration

```swift
.interactiveDismiss(
    isPresented: $isPresented,
    configuration: InteractiveDismissConfiguration(
        direction: .down,
        dismissThreshold: 200,        // Distance in points to trigger dismiss
        velocityThreshold: 500,        // Velocity in pt/s to trigger dismiss
        showVisualFeedback: true,      // Scale down during drag
        dimBackground: true,           // Fade background during drag
        onDismiss: {
            print("Dismissed!")
        }
    )
)
```

### Dismissal Logic

The gesture will trigger dismissal if **either** condition is met:

1. **Distance**: Drag distance exceeds `dismissThreshold` (default: 200pt)
2. **Velocity**: Drag velocity exceeds `velocityThreshold` (default: 500pt/s)

If neither condition is met, the view springs back to its original position.

### Visual Feedback

When `showVisualFeedback` is enabled:
- View scales down slightly (0.9x) as you drag
- Creates the "shrinking" effect seen in iOS Photos

### Example: Full Screen Modal

```swift
struct FullScreenCard: View {
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if isExpanded {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .onTapGesture {
                        isExpanded = false
                    }
                
                CardContent()
                    .interactiveDismiss(
                        isPresented: $isExpanded,
                        direction: .down,
                        onDismiss: {
                            print("Card dismissed")
                        }
                    )
            }
        }
    }
}
```

---

## Interactive Navigation Gestures

### Basic Usage

```swift
struct ContentView: View {
    var body: some View {
        NavigationStack {
            DetailView()
                .interactiveNavigation(
                    onBack: {
                        // Handle back gesture
                        print("Going back")
                    },
                    onForward: {
                        // Handle forward gesture
                        print("Going forward")
                    }
                )
        }
    }
}
```

### Edge Swipes

Navigation gestures are triggered from screen edges by default (just like Safari):

- **Left edge → Right**: Back navigation
- **Right edge → Left**: Forward navigation

```swift
.interactiveNavigation(
    configuration: InteractiveNavigationConfiguration(
        enableEdgeSwipe: true,      // Only trigger from edges
        edgeInset: 20,              // Edge detection zone (in points)
        navigationThreshold: 100,   // Distance to trigger navigation
        velocityThreshold: 400,     // Velocity to trigger navigation
        showVisualFeedback: true,   // Show chevron indicators
        onBack: { /* ... */ },
        onForward: { /* ... */ }
    )
)
```

### Full-Screen Swipes

Disable edge detection to allow swipes from anywhere:

```swift
.interactiveNavigation(
    configuration: InteractiveNavigationConfiguration(
        enableEdgeSwipe: false  // Allow swipes from anywhere
    )
)
```

### Visual Indicators

When `showVisualFeedback` is enabled, animated chevrons appear:

- **Left edge swipe**: Blue circle with `←` chevron
- **Right edge swipe**: Blue circle with `→` chevron

The indicators fade in as you drag and track your finger movement.

### Navigation Logic

Like dismiss gestures, navigation triggers when:

1. **Distance**: Drag exceeds `navigationThreshold` (default: 100pt)
2. **Velocity**: Drag velocity exceeds `velocityThreshold` (default: 400pt/s)

Otherwise, the view springs back.

---

## Combining Gestures

You can combine both dismiss and navigation gestures on the same view:

```swift
DetailView()
    .interactiveDismiss(
        isPresented: $isExpanded,
        direction: .down
    )
    .interactiveNavigation(
        onBack: { /* ... */ },
        onForward: { /* ... */ }
    )
```

**Gesture Priority:**
- Vertical drags → Dismiss gesture
- Horizontal drags → Navigation gesture

The system automatically distinguishes between gesture types based on drag direction.

---

## Integration with Matched Transitions

Interactive gestures work seamlessly with `matchedGeometryEffect`:

```swift
struct CardExpansion: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if isExpanded {
                // Full screen version
                ExpandedCard()
                    .matchedTransition(id: .card, in: namespace)
                    .interactiveDismiss(
                        isPresented: $isExpanded,
                        direction: .down
                    )
            } else {
                // Compact version
                CompactCard()
                    .matchedTransition(id: .card, in: namespace)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            isExpanded = true
                        }
                    }
            }
        }
    }
}
```

The dismiss gesture automatically animates the matched geometry back to its source position.

---

## Best Practices

### 1. Choose Appropriate Directions

- **Down**: Full-screen modals, sheets, detail views
- **Up**: Bottom sheets expanding upward
- **Left/Right**: Horizontal carousels, page navigation

### 2. Adjust Thresholds for Content

```swift
// Large full-screen content - require more distance
dismissThreshold: 250

// Small cards - allow easier dismissal
dismissThreshold: 150

// Fast-paced games - higher velocity threshold
velocityThreshold: 800
```

### 3. Provide Visual Feedback

Always enable `showVisualFeedback` for:
- Full-screen presentations
- Modal views
- Detail overlays

Disable for:
- Small inline components
- List item swipes
- Custom gesture areas

### 4. Combine with Background Taps

```swift
ZStack {
    if isExpanded {
        // Tap background to dismiss
        Color.black.opacity(0.5)
            .ignoresSafeArea()
            .onTapGesture {
                isExpanded = false
            }
        
        // Swipe to dismiss
        Content()
            .interactiveDismiss(isPresented: $isExpanded)
    }
}
```

Provide multiple ways to dismiss:
- ✅ Swipe gesture
- ✅ Background tap
- ✅ Close button

### 5. Handle Dismissal Callbacks

```swift
.interactiveDismiss(
    isPresented: $isExpanded,
    onDismiss: {
        // Clean up state
        resetContent()
        
        // Analytics
        logDismissal()
        
        // Notify parent
        onDismissCallback?()
    }
)
```

---

## Performance

### Gesture Recognition

All gestures use SwiftUI's native `DragGesture` with optimized thresholds:
- Minimum distance: 10pt before recognition starts
- 60 FPS tracking during drag
- Spring animations with hardware acceleration

### Memory

- No retained closures during idle state
- State cleanup on dismissal
- Minimal view overhead

### Best Practices

```swift
// ✅ Good: Efficient state management
@State private var isPresented = false

// ❌ Avoid: Complex computations in gesture handlers
.interactiveDismiss(
    isPresented: $isPresented,
    onDismiss: {
        heavyComputation() // Move to task or background
    }
)

// ✅ Good: Defer heavy work
.interactiveDismiss(
    isPresented: $isPresented,
    onDismiss: {
        Task {
            await heavyComputation()
        }
    }
)
```

---

## Examples

### Example 1: Photo Gallery

```swift
struct PhotoGallery: View {
    @State private var selectedPhoto: Photo?
    
    var body: some View {
        ZStack {
            // Grid
            LazyVGrid(columns: columns) {
                ForEach(photos) { photo in
                    Thumbnail(photo: photo)
                        .onTapGesture {
                            selectedPhoto = photo
                        }
                }
            }
            
            // Full screen detail
            if let photo = selectedPhoto {
                PhotoDetail(photo: photo)
                    .interactiveDismiss(
                        isPresented: Binding(
                            get: { selectedPhoto != nil },
                            set: { if !$0 { selectedPhoto = nil } }
                        ),
                        direction: .down
                    )
            }
        }
    }
}
```

### Example 2: Navigation Stack

```swift
struct Browser: View {
    @State private var pages: [Page] = [.home]
    
    var body: some View {
        CurrentPage(page: pages.last!)
            .interactiveNavigation(
                onBack: {
                    if pages.count > 1 {
                        _ = pages.popLast()
                    }
                },
                onForward: {
                    // Implement history forward
                }
            )
    }
}
```

### Example 3: Bottom Sheet

```swift
struct BottomSheet: View {
    @State private var isPresented = false
    
    var body: some View {
        VStack {
            Button("Show Sheet") {
                isPresented = true
            }
        }
        .sheet(isPresented: $isPresented) {
            SheetContent()
                .interactiveDismiss(
                    isPresented: $isPresented,
                    direction: .down
                )
        }
    }
}
```

---

## API Reference

### InteractiveDismissConfiguration

```swift
public struct InteractiveDismissConfiguration {
    public let direction: DismissDirection
    public let dismissThreshold: CGFloat          // Default: 200
    public let velocityThreshold: CGFloat         // Default: 500
    public let showVisualFeedback: Bool          // Default: true
    public let dimBackground: Bool               // Default: true
    public let onDismiss: (() -> Void)?          // Default: nil
}
```

### InteractiveNavigationConfiguration

```swift
public struct InteractiveNavigationConfiguration {
    public let enableEdgeSwipe: Bool             // Default: true
    public let edgeInset: CGFloat                // Default: 20
    public let navigationThreshold: CGFloat      // Default: 100
    public let velocityThreshold: CGFloat        // Default: 400
    public let showVisualFeedback: Bool         // Default: true
    public let onBack: (() -> Void)?            // Default: nil
    public let onForward: (() -> Void)?         // Default: nil
}
```

### DismissDirection

```swift
public enum DismissDirection: Sendable {
    case down
    case up
    case left
    case right
}
```

---

## Troubleshooting

### Gesture Not Triggering

**Problem**: Gesture doesn't fire
**Solutions**:
- Check that `isPresented` is `true`
- Verify gesture isn't blocked by child views
- Add `.allowsHitTesting(true)` if needed

### Conflicting Gestures

**Problem**: Multiple gestures interfere
**Solutions**:
- Use different directions for different gestures
- Adjust `minimumDistance` on `DragGesture`
- Consider gesture priority with `.highPriorityGesture()`

### Poor Performance

**Problem**: Laggy during drag
**Solutions**:
- Reduce view complexity in dragged content
- Disable `showVisualFeedback` for complex views
- Profile with Instruments

### Spring Back Too Slow

**Problem**: View takes too long to return
**Solutions**:
- Reduce spring duration: `.spring(duration: 0.2)`
- Increase damping: `dampingFraction: 1.0`

---

## Edge Gesture Customization

### Custom Gesture Icons

By default, edge gestures display chevron arrows as visual indicators during the swipe. However, you can customize these icons to match UI elements in your app, creating a more cohesive visual experience.

#### Basic Custom Icon

```swift
EdgeGestureAction.settingsFromRight(
    customIcon: CustomGestureIcon(
        iconName: "gearshape.fill"  // Use gear icon instead of chevron
    )
) {
    showSettings = true
}
```

#### Matching Button Position and Size

For the best user experience, position the gesture icon to match an existing button:

```swift
// Settings button in top-right corner
Button {
    showSettings = true
} label: {
    Image(systemName: "gearshape.fill")
        .font(.title2)
        .frame(width: 44, height: 44)
        .background(Color.purple.gradient)
        .clipShape(Circle())
}
.padding()

// Edge gesture with matching icon
.rightEdge(
    accessibilityLabel: "Open settings",
    customIcon: CustomGestureIcon(
        iconName: "gearshape.fill",      // Same icon as button
        alignment: .topTrailing,          // Same position as button
        offset: CGSize(width: -24, height: 24),  // Fine-tune position
        size: 24                          // Icon size
    )
) {
    showSettings = true
}
```

#### CustomGestureIcon Properties

```swift
public struct CustomGestureIcon: Sendable {
    /// SF Symbol name (e.g., "gearshape.fill", "person.circle.fill")
    public let iconName: String
    
    /// Custom alignment (e.g., .topTrailing, .bottomLeading)
    /// If nil, uses default edge-based alignment
    public let alignment: Alignment?
    
    /// Custom offset from the alignment point
    /// If nil, uses default edge-based offset with gesture progress
    public let offset: CGSize?
    
    /// Custom icon size (default: 30)
    public let size: CGFloat?
}
```

#### Example: Complete Custom Setup

```swift
struct AppView: View {
    @State private var showSettings = false
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ContentView()
                .overlay(alignment: .topTrailing) {
                    // Visible settings button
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
                    .padding()
                }
                .smartEdgeGestures(
                    navigationPath: $navigationPath,
                    actions: [
                        // Settings gesture with matching icon
                        .rightEdge(
                            accessibilityLabel: "Open settings",
                            customIcon: CustomGestureIcon(
                                iconName: "gearshape.fill",
                                alignment: .topTrailing,
                                offset: CGSize(width: -24, height: 24),
                                size: 24
                            )
                        ) {
                            showSettings = true
                        }
                    ]
                )
        }
    }
}
```

#### Use Cases

**Default Arrow Icons** (no customIcon):
- Back/forward navigation
- Generic swipe actions
- When no specific UI element is associated with the gesture

**Custom Icons with Position**:
- Opening settings (gear icon at button position)
- User profile (person icon at avatar position)
- Notifications (bell icon at notification button)
- Search (magnifying glass at search button)

#### Best Practices

1. **Match Existing UI**: When a gesture triggers an action associated with a visible button, use the same icon
2. **Consistent Sizing**: Keep gesture icons similar in size to the buttons they represent
3. **Appropriate Icons**: Choose icons that clearly communicate the action being performed
4. **Accessibility**: Always provide clear accessibility labels regardless of custom icons

```swift
// ✅ Good: Icon matches purpose and button
.rightEdge(
    accessibilityLabel: "Open settings",
    customIcon: CustomGestureIcon(iconName: "gearshape.fill")
)

// ❌ Avoid: Misleading icon
.rightEdge(
    accessibilityLabel: "Open settings",
    customIcon: CustomGestureIcon(iconName: "house.fill")  // Wrong icon
)
```

---

## See Also

- [Matched Transitions](./MatchedTransitions.md)
- [Expansion Modes](./ExpansionModes.md)
- [Core Concepts](../Sources/FluidTransitions/FluidTransitions.docc/CoreConcepts.md)



