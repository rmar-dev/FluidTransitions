# Expansion Modes

FluidTransitions provides two expansion modes that control how views behave during transitions: **Push Content** and **Overlay**.

## Overview

The `ExpansionMode` enum defines whether an expanding view affects the layout of surrounding content or appears as an overlay on top.

```swift
public enum ExpansionMode {
    case pushContent  // View is part of layout (default)
    case overlay      // View overlays on top
}
```

## Usage

Apply expansion mode behavior using the `.expansionContainer()` modifier:

```swift
YourView()
    .expansionContainer(
        mode: .overlay,
        isExpanded: $isExpanded
    )
```

## Push Content Mode

In this mode, the view is part of the normal layout hierarchy. When it expands, it **pushes other content around**.

### Characteristics
- ✅ Part of the layout flow
- ✅ Affects surrounding views
- ✅ Ideal for inline expansions
- ✅ Works within ScrollViews and Lists

### Example
```swift
struct InlineCardView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            Text("Header")
            
            // Card expands inline
            Card()
                .matchedTransition(id: .card, in: namespace)
                .frame(height: isExpanded ? 400 : 100)
                .expansionContainer(
                    mode: .pushContent,
                    isExpanded: $isExpanded
                )
                .onTapGesture {
                    withAnimation { isExpanded.toggle() }
                }
            
            Text("Footer") // This gets pushed down when card expands
        }
    }
}
```

## Overlay Mode

In this mode, the view is rendered in a ZStack overlay. When it expands, it **appears on top** without affecting layout.

### Characteristics
- ✅ Independent of layout
- ✅ Doesn't affect surrounding views
- ✅ Includes dimmed background
- ✅ Includes close button
- ✅ Ideal for modal-like experiences

### Example
```swift
struct OverlayCardView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            Text("Header") // Stays in place
            
            // Card overlays on top
            Card()
                .matchedTransition(id: .card, in: namespace)
                .frame(height: isExpanded ? 400 : 100)
                .expansionContainer(
                    mode: .overlay,
                    isExpanded: $isExpanded,
                    dimBackground: true,
                    backgroundOpacity: 0.5,
                    showCloseButton: true
                )
                .onTapGesture {
                    withAnimation { isExpanded.toggle() }
                }
            
            Text("Footer") // Stays in place
        }
    }
}
```

## Customization Options

The `.expansionContainer()` modifier provides several customization options:

```swift
.expansionContainer(
    mode: .overlay,                    // Expansion mode
    isExpanded: $isExpanded,           // Binding to expansion state
    target: .fullScreen,               // Target size for expansion
    dimBackground: true,               // Show dimmed background (overlay mode)
    backgroundOpacity: 0.5,            // Background opacity (0.0 - 1.0)
    showCloseButton: true,             // Show close button (overlay mode)
    onDismiss: { print("Dismissed") }  // Optional dismiss callback
)
```

### Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `mode` | `ExpansionMode` | - | The expansion mode to use |
| `isExpanded` | `Binding<Bool>` | - | Binding to the expansion state |
| `target` | `ExpansionTarget?` | `nil` | Target size for expansion (see below) |
| `dimBackground` | `Bool` | `true` | Whether to dim background in overlay mode |
| `backgroundOpacity` | `Double` | `0.5` | Opacity of the dimmed background |
| `showCloseButton` | `Bool` | `true` | Whether to show close button in overlay mode |
| `onDismiss` | `(() -> Void)?` | `nil` | Optional callback when dismissed |

### Expansion Targets

The `target` parameter controls how large the view expands:

| Target | Description | Use Case |
|--------|-------------|----------|
| `nil` | Natural size (no constraint) | Card expansions with defined sizes |
| `.fullScreen` | Fill screen (respects safe area) | **Most common** - Full screen with safe insets |
| `.fullScreenEdgeToEdge` | Fill screen (ignores safe area) | True edge-to-edge, under notch/home indicator |
| `.custom(CGSize)` | Custom size | Specific dimensions like 400x600 |

## Best Practices

### When to Use Push Content
- ✅ List item details
- ✅ Inline card expansions
- ✅ Accordion-style UI
- ✅ When context matters
- ✅ Progressive disclosure

### When to Use Overlay
- ✅ Full focus required
- ✅ Modal-like behavior
- ✅ Media viewers (photos, videos)
- ✅ Distraction-free reading
- ✅ Temporary detail views

## Combining with Matched Geometry

Expansion modes work seamlessly with matched geometry effects:

```swift
struct CombinedExample: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        Card()
            .matchedTransition(
                id: .card,
                in: namespace,
                properties: .frame  // Matched geometry
            )
            .frame(height: isExpanded ? 400 : 100)
            .expansionContainer(
                mode: .overlay,     // Expansion behavior
                isExpanded: $isExpanded
            )
            .onTapGesture {
                withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
                    isExpanded.toggle()
                }
            }
    }
}
```

## Animation

Both modes respect the animation you provide:

```swift
withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
    isExpanded.toggle()
}

// Or with custom animation
withAnimation(.easeInOut(duration: 0.4)) {
    isExpanded.toggle()
}
```

## Platform Support

- ✅ iOS 17.0+
- ✅ macOS 14.0+
- ✅ All screen sizes
- ✅ Works with ScrollView, List, LazyVStack, etc.

## See Also

- [Matched Transitions](./MatchedTransitions.md)
- [Getting Started](./GettingStarted.md)
- [Core Concepts](../Sources/FluidTransitions/FluidTransitions.docc/CoreConcepts.md)

