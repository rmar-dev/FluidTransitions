# Expandable Card API

The `ExpandableCard` component provides a high-level, declarative API for creating expandable cards with custom hero content and optional info panels.

## Overview

`ExpandableCard` encapsulates the complete pattern of an expandable card, including:
- Custom hero content (icon, text, images, etc.)
- Optional info panels (buttons, metadata, actions)
- Background styling (gradients, glass effects)
- Expansion behavior (push/overlay modes)
- Alignment and spacing controls

## Basic Usage

### Simple Card with Hero Content

```swift
struct MyView: View {
    @State private var isExpanded = false
    @TransitionNamespace var namespace
    
    var body: some View {
        ExpandableCard(
            id: .myCard,
            namespace: namespace,
            isExpanded: $isExpanded,
            expansionMode: .overlay,
            expansionTarget: .fullScreen
        ) { isExpanded in
            // Hero content - receives isExpanded state
            VStack(spacing: isExpanded ? 40 : 8) {
                Image(systemName: "star.fill")
                    .font(.system(size: 40))
                    .scaleEffect(isExpanded ? 2.0 : 1.0)
                
                Text("My Card")
                    .font(.caption)
                    .scaleEffect(isExpanded ? 3.0 : 1.0)
            }
        }
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
    }
}
```

### Card with Hero Content and Info Panel

```swift
ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    expansionMode: .overlay,
    expansionTarget: .fullView,
    infoPanelVisibility: .destinationOnly,  // Only show when expanded
    infoPanelAlignment: TransitionAlignment(source: .bottom, destination: .bottom)
) { isExpanded in
    // Hero content
    VStack {
        Image(systemName: "photo")
        Text("Gallery")
    }
} infoPanel: {
    // Info panel content
    HStack(spacing: 16) {
        Button("Like") { }
        Button("Share") { }
        Button("Download") { }
    }
    .padding()
    .background(.ultraThinMaterial)
    .cornerRadius(12)
}
```

## API Reference

### Required Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `id` | `TransitionID` | Unique identifier for the matched transition |
| `namespace` | `Namespace.ID` | Namespace for coordinating transitions |
| `isExpanded` | `Binding<Bool>` | Binding to expansion state |
| `heroContent` | `(Bool) -> HeroContent` | Builder for hero content (receives isExpanded) |

### Expansion Configuration

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `expansionMode` | `ExpansionMode` | `.overlay` | How the card expands (`.pushContent` or `.overlay`) |
| `expansionTarget` | `ExpansionTarget?` | `.fullView` | Target size (`.custom(size)`, `.fullView`, `.fullScreen`, `nil`) |
| `dimBackground` | `Bool` | `true` | Dim background in overlay mode |
| `backgroundOpacity` | `Double` | `0.5` | Opacity of dimmed background |
| `showCloseButton` | `Bool` | `true` | Show close button in overlay mode |

### Content Configuration

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `heroContentAlignment` | `TransitionAlignment` | `.centered` | Alignment of hero content |
| `infoPanelAlignment` | `TransitionAlignment` | bottom→bottom | Alignment of info panel |
| `infoPanelVisibility` | `ContentVisibility` | `.destinationOnly` | When to show info panel |
| `infoPanelSpacing` | `CGFloat` | `16` | Spacing around info panel |
| `heroIconScale` | `CGFloat` | `1.0` | Scale multiplier for icons when expanded |
| `heroTextScale` | `CGFloat` | `1.0` | Scale multiplier for text when expanded |
| `infoPanel` | `() -> InfoPanel` | `nil` | Optional builder for info panel |

### Styling Configuration

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `backgroundGradient` | `[Color]` | Blue gradient | Colors for card background |
| `cornerRadius` | `(collapsed: CGFloat, expanded: CGFloat)` | `(20, 32)` | Corner radii for both states |
| `shadowRadius` | `(collapsed: CGFloat, expanded: CGFloat)` | `(15, 30)` | Shadow radii for both states |

## Content Visibility Options

Control when info panels appear:

```swift
public enum ContentVisibility {
    case sourceOnly       // Only when collapsed
    case destinationOnly  // Only when expanded
    case always           // Always visible
    case never            // Never visible
}
```

## Examples

### Gallery Card with Actions

```swift
ExpandableCard(
    id: .gallery,
    namespace: namespace,
    isExpanded: $isExpanded,
    expansionMode: .overlay,
    expansionTarget: .fullScreen,
    infoPanelVisibility: .always,
    backgroundGradient: [.purple, .blue, .indigo]
) { isExpanded in
    VStack {
        Image("photo")
            .resizable()
            .scaledToFit()
        if isExpanded {
            Text("Photo Title")
                .font(.title)
        }
    }
} infoPanel: {
    HStack {
        Button(action: { /* like */ }) {
            Image(systemName: "heart")
        }
        Button(action: { /* share */ }) {
            Image(systemName: "square.and.arrow.up")
        }
        Button(action: { /* delete */ }) {
            Image(systemName: "trash")
        }
    }
}
```

### Product Card with Details

```swift
ExpandableCard(
    id: .product,
    namespace: namespace,
    isExpanded: $isExpanded,
    expansionMode: .pushContent,
    expansionTarget: .custom(width: 400, height: 600),
    infoPanelAlignment: TransitionAlignment(source: .topTrailing, destination: .topTrailing),
    infoPanelVisibility: .destinationOnly
) { isExpanded in
    VStack {
        Image(product.image)
        Text(product.name)
            .font(isExpanded ? .title : .caption)
    }
} infoPanel: {
    VStack(alignment: .leading) {
        Text("$\(product.price)")
            .font(.title3.bold())
        HStack {
            Button("Add to Cart") { }
            Button("Buy Now") { }
        }
    }
    .padding()
    .background(.thinMaterial)
    .cornerRadius(12)
}
```

### Custom Styled Card

```swift
ExpandableCard(
    id: .custom,
    namespace: namespace,
    isExpanded: $isExpanded,
    expansionMode: .overlay,
    expansionTarget: .fullView,
    backgroundGradient: [.red, .orange, .yellow],
    cornerRadius: (collapsed: 16, expanded: 24),
    shadowRadius: (collapsed: 10, expanded: 20)
) { isExpanded in
    ZStack {
        if !isExpanded {
            // Compact view
            Text("Tap to expand")
        } else {
            // Expanded view
            VStack {
                Text("Expanded!")
                    .font(.largeTitle)
                Text("More content here...")
            }
        }
    }
}
```

## Integration with Expansion Container

`ExpandableCard` uses `expansionContainer` internally, but provides a higher-level API. If you need more control, you can still use `expansionContainer` directly:

```swift
MyCustomView()
    .expansionContainer(
        mode: .overlay,
        isExpanded: $isExpanded,
        target: .fullScreen,
        dimBackground: true
    )
```

## Best Practices

1. **Hero Content Scaling**: Use the `heroIconScale` and `heroTextScale` parameters for consistent scaling, or handle it manually in your hero content builder.

2. **Info Panel Positioning**: Choose appropriate alignments based on your content:
   - `.bottom` for action buttons
   - `.topTrailing` for metadata/badges
   - `.centered` for important CTAs

3. **Content Visibility**: Use `.destinationOnly` for most info panels to avoid cluttering the collapsed state.

4. **Background Gradients**: Match your app's color scheme for a cohesive look.

5. **Expansion Targets**:
   - `.fullScreen` for immersive experiences
   - `.fullView` for contained expansion
   - `.custom(size)` for precise control

## Migration from Manual Implementation

**Before** (manual implementation):
```swift
ZStack {
    // Background
    LinearGradient(...)
    Rectangle().fill(.ultraThinMaterial)
}
.overlay {
    // Hero content
    VStack { ... }
}
.overlay {
    // Info panel
    if showInfo {
        HStack { ... }
    }
}
.matchedTransition(id: .card, in: namespace)
.expansionContainer(mode: .overlay, isExpanded: $isExpanded)
```

**After** (using ExpandableCard):
```swift
ExpandableCard(
    id: .card,
    namespace: namespace,
    isExpanded: $isExpanded,
    expansionMode: .overlay
) { isExpanded in
    // Hero content
    VStack { ... }
} infoPanel: {
    // Info panel
    HStack { ... }
}
```

Cleaner, more declarative, and easier to maintain!

