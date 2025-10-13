# FluidTransitions API Components

This document provides a comprehensive overview of the core API components available in FluidTransitions.

## Core Types

### TransitionAlignment

Defines alignment positions for source and destination states in a transition.

```swift
// Create custom alignment
let alignment = TransitionAlignment(source: .center, destination: .top)

// Or use presets
let alignment = TransitionAlignment.centerToTop
let alignment = TransitionAlignment.centered
let alignment = TransitionAlignment.leadingToCenter
```

**Common Presets:**
- `.centered` - Content stays centered
- `.centerToTop` - Moves from center to top
- `.centerToBottom` - Moves from center to bottom
- `.centerToLeading` / `.centerToTrailing` - Horizontal movement
- `.topToCenter` / `.bottomToCenter` - Vertical to center
- `.topLeadingToCenter` - Corner to center transitions

**Usage:**
```swift
@State private var contentAlignment = TransitionAlignment.centerToTop

// Apply to view
.overlay(alignment: contentAlignment.alignment(for: isExpanded)) {
    ContentView()
}
```

---

### ContentVisibility

Controls when content should be visible during a transition.

```swift
public enum ContentVisibility {
    case sourceOnly       // Show when compact
    case destinationOnly  // Show when expanded
    case always          // Always visible
    case never           // Never visible
}
```

**Usage:**
```swift
@State private var visibility: ContentVisibility = .destinationOnly

// Check visibility
if visibility.shouldShow(isExpanded: isExpanded) {
    DetailView()
}

// Or use the modifier
DetailView()
    .conditionalContent(
        visibility: .destinationOnly,
        isExpanded: isExpanded
    )
```

---

### ExpansionMode

Defines how a view expands during a transition.

```swift
public enum ExpansionMode {
    case pushContent  // View is part of layout
    case overlay      // View overlays on top
}
```

**Push Content Mode:**
- View expands within the layout
- Pushes other content around
- Perfect for inline expansions

**Overlay Mode:**
- View overlays on top
- Doesn't affect layout
- Perfect for modal-like experiences

**Usage:**
```swift
.expansionContainer(
    mode: .overlay,
    isExpanded: $isExpanded
)
```

---

### ExpansionTarget

Defines the target size for view expansion.

```swift
public enum ExpansionTarget {
    case custom(CGSize)  // Expand to custom size
    case fullWindow      // Fill window (respects safe area)
    case fullScreen      // Fill entire screen (ignores safe area)
}
```

**Usage:**
```swift
// Full screen expansion
.expansionContainer(
    mode: .overlay,
    isExpanded: $isExpanded,
    target: .fullScreen
)

// Custom size
.expansionContainer(
    mode: .overlay,
    isExpanded: $isExpanded,
    target: .custom(CGSize(width: 400, height: 600))
)
```

---

### ContainerSpacing

Configuration for spacing around conditional content containers.

```swift
// Create custom spacing
let spacing = ContainerSpacing(source: 8, destination: 24)

// Or use presets
let spacing = ContainerSpacing.compact          // 8pt both states
let spacing = ContainerSpacing.regular          // 16pt both states
let spacing = ContainerSpacing.spacious         // 24pt both states
let spacing = ContainerSpacing.compactToSpacious // 8pt → 24pt
```

**Features:**
- Separate spacing for source and destination
- Smooth interpolation during transition
- Preset configurations for common cases

**Usage:**
```swift
let spacing = ContainerSpacing.compactToSpacious
let current = spacing.spacing(for: isExpanded)
let interpolated = spacing.interpolated(progress: 0.5)
```

---

### TransitionConfiguration

Enhanced configuration for customizing transition behavior.

```swift
let config = TransitionConfiguration(
    properties: [.frame, .opacity],
    duration: 0.4,
    animation: .spring(),
    expansionMode: .overlay,
    expansionTarget: .fullScreen,
    alignment: .centerToTop
)
```

**New Properties:**
- `expansionMode: ExpansionMode?` - How the view expands
- `expansionTarget: ExpansionTarget?` - Target size for expansion
- `alignment: TransitionAlignment?` - Content alignment configuration

**Preset Configurations:**
```swift
// Existing presets
.spring, .linear, .easeInOut
.quick, .dramatic, .interactive

// New expansion presets
.overlayFullScreen  // Overlay with full screen target
.overlayFullWindow  // Overlay with full window target
.pushContent        // Push content mode
```

---

## Alignment Helpers

Extensions on `Alignment` for common operations.

### Properties

```swift
let alignment = Alignment.top

alignment.opposite      // .bottom
alignment.isEdge        // true (not center)
alignment.isCorner      // false (not diagonal)
alignment.isTop         // true
alignment.isBottom      // false
alignment.isLeading     // false
alignment.isTrailing    // false
alignment.adjacent      // [.topLeading, .topTrailing]
```

### Examples

```swift
// Get opposite alignment
let opposite = contentAlignment.source.opposite

// Check if corner position
if alignment.isCorner {
    // Apply special handling for corners
}

// Get adjacent alignments
for adj in alignment.adjacent {
    print("Adjacent: \(adj)")
}
```

---

## View Modifiers

### expansionContainer

Wraps a view with expansion mode behavior.

```swift
.expansionContainer(
    mode: .overlay,              // Expansion mode
    isExpanded: $isExpanded,     // State binding
    target: .fullScreen,         // Target size (optional)
    dimBackground: true,         // Dim background in overlay mode
    backgroundOpacity: 0.5,      // Background opacity
    showCloseButton: true,       // Show close button
    onDismiss: { }               // Dismiss callback
)
```

### conditionalContent

Conditionally shows content based on transition state.

```swift
DetailView()
    .conditionalContent(
        visibility: .destinationOnly,  // When to show
        isExpanded: isExpanded,        // Current state
        transition: .opacity           // Transition animation
    )
```

---

## Complete Example

Here's how to use all these components together:

```swift
struct CardTransition: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    // Use API types
    @State private var contentAlignment = TransitionAlignment.centerToTop
    @State private var containerVisibility: ContentVisibility = .destinationOnly
    @State private var spacing = ContainerSpacing.compactToSpacious
    
    var body: some View {
        Card()
            .matchedTransition(id: .card, in: namespace)
            .frame(height: isExpanded ? 500 : 100)
            .overlay(alignment: contentAlignment.alignment(for: isExpanded)) {
                Content()
                    .padding(spacing.spacing(for: isExpanded))
            }
            .overlay {
                if containerVisibility.shouldShow(isExpanded: isExpanded) {
                    AuxiliaryView()
                }
            }
            .expansionContainer(
                mode: .overlay,
                isExpanded: $isExpanded,
                target: .fullWindow
            )
            .onTapGesture {
                withAnimation(.spring()) {
                    isExpanded.toggle()
                }
            }
    }
}
```

---

## Migration Guide

### Before (Example Code)

```swift
@State private var compactAlignment: Alignment = .center
@State private var expandedAlignment: Alignment = .top

.overlay(alignment: isExpanded ? expandedAlignment : compactAlignment) {
    Content()
}
```

### After (API Code)

```swift
@State private var contentAlignment = TransitionAlignment.centerToTop

.overlay(alignment: contentAlignment.alignment(for: isExpanded)) {
    Content()
}
```

### Benefits

✅ **Type Safety** - Enforces source/destination pairing  
✅ **Presets** - Common patterns built-in  
✅ **Less State** - One variable instead of two  
✅ **Better Intent** - Clearly shows transition direction  
✅ **Composable** - Works with other API components  

---

## Best Practices

1. **Use Presets When Possible**
   ```swift
   // Good
   let alignment = TransitionAlignment.centerToTop
   
   // Also good when custom needed
   let alignment = TransitionAlignment(source: .leading, destination: .topTrailing)
   ```

2. **Combine API Types**
   ```swift
   let config = TransitionConfiguration.overlayFullScreen
   let alignment = TransitionAlignment.centered
   let visibility = ContentVisibility.destinationOnly
   ```

3. **Leverage Helper Properties**
   ```swift
   if alignment.isCorner {
       // Special handling for diagonal positions
   }
   
   let oppositeAlignment = TransitionAlignment(
       source: current.source.opposite,
       destination: current.destination
   )
   ```

4. **Use ContentVisibility for Auxiliary Views**
   ```swift
   @State private var toolbarVisibility: ContentVisibility = .destinationOnly
   
   if toolbarVisibility.shouldShow(isExpanded: isExpanded) {
       Toolbar()
   }
   ```

---

## See Also

- [Expansion Modes](./ExpansionModes.md)
- [Matched Transitions](./MatchedTransitions.md)
- [Getting Started](./GettingStarted.md)




