# Info Panel Layout System

A smart, rule-based layout system for positioning and sizing info panels within expandable cards.

## Overview

The Info Panel Layout System provides intelligent space management that:
- ✅ **Adapts to available space** automatically
- ✅ **Respects size constraints** (min/max dimensions)
- ✅ **Prevents overlapping** with hero content
- ✅ **Supports multiple layout modes** for different use cases
- ✅ **Animates size changes** smoothly
- ✅ **Works with any content** through flexible rules

## Core Concepts

### 1. Layout Modes

Different strategies for how the info panel occupies space:

#### `compact`
Takes only the natural size of its content.
```swift
InfoPanelLayout(mode: .compact)
```
**Use when:** You have a small action bar or metadata that shouldn't take up much space.

#### `flexible(maxHeight:maxWidth:)`
Grows to fill available space up to optional maximums.
```swift
InfoPanelLayout(
    mode: .flexible(maxHeight: 200, maxWidth: nil)
)
```
**Use when:** Content can grow but shouldn't exceed certain dimensions.

#### `fill`
Fills all available space after hero content takes its space.
```swift
InfoPanelLayout(mode: .fill)
```
**Use when:** Info panel is the primary content (e.g., scrollable details).

#### `fixed(width:height:)`
Fixed size regardless of available space.
```swift
InfoPanelLayout(
    mode: .fixed(width: 300, height: 80)
)
```
**Use when:** You need exact, predictable dimensions.

#### `percentage(height:width:)`
Takes a percentage of available space.
```swift
InfoPanelLayout(
    mode: .percentage(height: 0.3, width: 1.0)  // 30% height, 100% width
)
```
**Use when:** You want proportional sizing relative to available space.

#### `adaptive(priority:)`
Smart mode that balances content needs with available space.
```swift
InfoPanelLayout(
    mode: .adaptive(priority: .standard)
)
```
**Use when:** You want the system to make intelligent decisions.

### 2. Positions

Where the info panel appears relative to the card:

| Position | Description | Typical Use |
|----------|-------------|-------------|
| `.top` | Top edge | Metadata, badges |
| `.bottom` | Bottom edge | Action buttons |
| `.leading` | Left edge | Navigation, sidebar |
| `.trailing` | Right edge | Secondary actions |
| `.topLeading` | Top-left corner | Status indicators |
| `.topTrailing` | Top-right corner | Close/more buttons |
| `.bottomLeading` | Bottom-left corner | Timestamps |
| `.bottomTrailing` | Bottom-right corner | Share/like buttons |
| `.center` | Centered | Primary CTA |
| `.overlay` | Floating overlay | Tooltips, popovers |

### 3. Constraints

Size limits that the system must respect:

```swift
InfoPanelLayout.Constraints(
    minWidth: 100,      // Minimum width
    maxWidth: 400,      // Maximum width
    minHeight: 44,      // Minimum height (tap target)
    maxHeight: 300,     // Maximum height
    aspectRatio: 16/9,  // Optional aspect ratio
    priority: .standard // Layout priority
)
```

#### Built-in Constraint Presets:

- **`.default`**: Reasonable defaults (min: 44pt, max: 300pt)
- **`.compact`**: Minimal space usage (min: 32pt, max: 100pt)
- **`.spacious`**: Generous space usage (min: 60pt, max: 500pt)
- **`.unconstrained`**: No limits

### 4. Layout Priority

Influences how aggressively the panel uses space:

- **`.low`** (0.3): Favor compactness, ~30% of available space
- **`.standard`** (0.5): Balance, ~50% of available space
- **`.high`** (0.7): Favor spaciousness, ~70% of available space

## Common Patterns

### Action Bar (Bottom)

Compact button row at the bottom:

```swift
let actionBar = InfoPanelLayout(
    mode: .compact,
    position: .bottom,
    constraints: Constraints(
        minHeight: 44,
        maxHeight: 80
    ),
    edgeInsets: EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16)
)

ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: actionBar
) { isExpanded in
    // Hero content
} infoPanel: {
    HStack(spacing: 12) {
        Button("Like") { }
        Button("Share") { }
        Button("Save") { }
    }
}
```

### Flexible Bottom Panel

Grows with content up to a maximum:

```swift
let flexiblePanel = InfoPanelLayout(
    mode: .flexible(maxHeight: 200),
    position: .bottom,
    constraints: .default
)

ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: flexiblePanel
) { isExpanded in
    // Hero content
} infoPanel: {
    VStack(alignment: .leading, spacing: 8) {
        Text("Title")
            .font(.headline)
        Text("Description that might wrap to multiple lines...")
            .font(.caption)
        HStack {
            Button("Action 1") { }
            Button("Action 2") { }
        }
    }
    .padding()
}
```

### Floating Overlay

Centered overlay that floats above content:

```swift
let overlay = InfoPanelLayout(
    mode: .compact,
    position: .overlay,
    constraints: Constraints(
        maxWidth: 300,
        maxHeight: 200
    ),
    edgeInsets: EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)
)

ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: overlay
) { isExpanded in
    // Hero content
} infoPanel: {
    VStack(spacing: 12) {
        Text("Important Message")
            .font(.headline)
        Text("This overlays the hero content")
        Button("Dismiss") { }
    }
    .padding()
    .background(.ultraThinMaterial)
    .cornerRadius(16)
}
```

### Full-Width Details Panel

Fills available space for detailed content:

```swift
let detailsPanel = InfoPanelLayout(
    mode: .fill,
    position: .bottom,
    constraints: Constraints(
        minHeight: 100,
        maxHeight: 400
    ),
    edgeInsets: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
)

ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: detailsPanel
) { isExpanded in
    // Hero content
} infoPanel: {
    ScrollView {
        VStack(alignment: .leading, spacing: 16) {
            Text("Details").font(.title2)
            // Lots of content...
        }
        .padding()
    }
}
```

### Adaptive Panel

Intelligently responds to content and space:

```swift
let adaptive = InfoPanelLayout(
    mode: .adaptive(priority: .standard),
    position: .bottom,
    constraints: .default
)

ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: adaptive
) { isExpanded in
    // Hero content
} infoPanel: {
    // Content that varies in size
    if isExpanded {
        // More content when expanded
        VStack {
            // ...
        }
    } else {
        // Less content when collapsed
        HStack {
            // ...
        }
    }
}
```

## Built-in Presets

Convenient presets for common layouts:

```swift
// Action bar at bottom
InfoPanelLayout.actionBar

// Flexible bottom panel
InfoPanelLayout.flexibleBottom

// Center overlay
InfoPanelLayout.centerOverlay

// Top metadata bar
InfoPanelLayout.topBar

// Trailing sidebar
InfoPanelLayout.sidebar

// Full width bottom
InfoPanelLayout.fullWidthBottom

// Adaptive panel
InfoPanelLayout.adaptive
```

## Usage in ExpandableCard

### Option 1: Using Presets

```swift
ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: .actionBar  // ✨ Just use a preset
) { isExpanded in
    VStack {
        Image(systemName: "star")
        Text("Card")
    }
} infoPanel: {
    HStack {
        Button("Like") { }
        Button("Share") { }
    }
}
```

### Option 2: Custom Configuration

```swift
ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: InfoPanelLayout(
        mode: .flexible(maxHeight: 250),
        position: .bottom,
        constraints: Constraints(
            minHeight: 60,
            maxHeight: 300,
            priority: .high
        ),
        edgeInsets: EdgeInsets(
            top: 8,
            leading: 16,
            bottom: 16,
            trailing: 16
        )
    )
) { isExpanded in
    // Hero content
} infoPanel: {
    // Info panel content
}
```

### Option 3: No Layout System (Legacy)

```swift
ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelSpacing: 16  // Use legacy padding
    // infoPanelLayout: nil (default)
) { isExpanded in
    // Hero content
} infoPanel: {
    // Info panel content
}
```

## How It Works

### Space Calculation

```
┌─────────────────────────────────────┐
│  Card (Total Space)                 │
│  ┌───────────────────────────────┐  │
│  │   Hero Content                │  │
│  │   (Takes space first)         │  │
│  └───────────────────────────────┘  │
│  ↓                                   │
│  Available Space                     │
│  ↓                                   │
│  ┌───────────────────────────────┐  │
│  │   Info Panel                  │  │
│  │   (Uses available space       │  │
│  │    according to mode & rules) │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

### Layout Process

1. **Hero Content Renders** → Takes its natural size
2. **Calculate Available Space** → Card size - Hero size - Edge insets
3. **Apply Layout Mode** → Determine ideal size based on mode
4. **Apply Constraints** → Clamp to min/max dimensions
5. **Position Panel** → Place according to position setting
6. **Animate** → Smoothly transition if `animatesSizeChanges` is true

### Rules Enforcement

The system guarantees:
- ✅ Min/max constraints are always respected
- ✅ Edge insets are always applied
- ✅ Available space calculations are accurate
- ✅ Overlaps are prevented (unless using `.overlay` position)
- ✅ Aspect ratios are maintained if specified

## Advanced Usage

### Dynamic Layout Based on State

```swift
struct MyCard: View {
    @State private var isExpanded = false
    @TransitionNamespace var namespace
    
    var infoPanelLayout: InfoPanelLayout {
        if isExpanded {
            // More space when expanded
            return InfoPanelLayout(
                mode: .flexible(maxHeight: 300),
                constraints: .spacious
            )
        } else {
            // Compact when collapsed
            return InfoPanelLayout(
                mode: .compact,
                constraints: .compact
            )
        }
    }
    
    var body: some View {
        ExpandableCard(
            id: .myCard,
            namespace: namespace,
            isExpanded: $isExpanded,
            infoPanelLayout: infoPanelLayout
        ) { isExpanded in
            // Hero
        } infoPanel: {
            // Info panel
        }
    }
}
```

### Conditional Layout by Device

```swift
#if os(iOS)
let layout: InfoPanelLayout = .actionBar
#elseif os(macOS)
let layout: InfoPanelLayout = .sidebar
#endif
```

### Calculate Available Space Manually

```swift
let availableSpace = InfoPanelLayoutCalculator.calculateAvailableSpace(
    cardSize: CGSize(width: 400, height: 600),
    heroSize: CGSize(width: 400, height: 300),
    position: .bottom,
    heroAlignment: .center
)
// availableSpace.height = 300
```

## Best Practices

1. **Start with Presets**: Use `.actionBar`, `.flexibleBottom`, etc. for common cases
2. **Use Constraints**: Always set `minHeight` at least 44pt for tap targets
3. **Test Both States**: Verify layout works in both collapsed and expanded states
4. **Consider Content**: Choose mode based on whether content is fixed or dynamic
5. **Animations**: Leave `animatesSizeChanges: true` for smooth transitions
6. **Floating Overlays**: Use `.overlay` position sparingly (they hide hero content)
7. **Accessibility**: Ensure interactive elements meet minimum size requirements

## Comparison: Before & After

### Before (Manual Padding)

```swift
VStack {
    // Hero content
}
.overlay(alignment: .bottom) {
    HStack {
        Button("Like") { }
        Button("Share") { }
    }
    .padding(16)  // Fixed padding, no space awareness
}
```

**Problems:**
- ❌ Fixed size, doesn't adapt
- ❌ Can overlap hero content
- ❌ No min/max constraints
- ❌ Manual positioning logic

### After (Smart Layout)

```swift
ExpandableCard(
    id: .card,
    namespace: namespace,
    isExpanded: $isExpanded,
    infoPanelLayout: .actionBar
) { isExpanded in
    // Hero content
} infoPanel: {
    HStack {
        Button("Like") { }
        Button("Share") { }
    }
}
```

**Benefits:**
- ✅ Adapts to available space
- ✅ Prevents overlaps
- ✅ Enforces constraints
- ✅ Declarative, easy to read

## Troubleshooting

### Panel Too Small
→ Increase `constraints.maxHeight` or use higher `priority`

### Panel Too Large
→ Use `.compact` mode or lower `constraints.maxHeight`

### Panel Overlaps Hero
→ Check position and ensure `.overlay` isn't being used unintentionally

### Not Animating
→ Set `animatesSizeChanges: true` in layout configuration

### Fixed Size Not Working
→ Use `.fixed(width:height:)` mode, not constraints alone

## Summary

The Info Panel Layout System provides **smart, rule-based space management** that:
- Automatically calculates available space
- Adapts to different content sizes
- Enforces size constraints and rules
- Works seamlessly with `ExpandableCard`
- Provides presets for common patterns
- Offers full customization when needed

Use it for **professional, polished info panel layouts** without manual calculations! 🎯

