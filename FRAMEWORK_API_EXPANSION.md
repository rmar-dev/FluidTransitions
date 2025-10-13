# Framework API Expansion: ExpandableCard Component

## Summary

We've moved the expandable card pattern from demo code into the framework layer, creating a reusable, high-level API component called `ExpandableCard`.

## What Was Added

### 1. New Component: `ExpandableCard`
**File**: `Sources/FluidTransitions/MatchedTransitions/ExpandableCard.swift`

A complete, declarative component for creating expandable cards with:
- **Custom Hero Content**: User-provided views (icons, text, images) that appear in the card
- **Optional Info Panels**: Additional overlays (buttons, metadata, actions) with configurable visibility
- **Built-in Styling**: Background gradients, glass effects, corner radii, shadows
- **Full Control**: Alignment, spacing, scaling, expansion behavior

### 2. Enhanced `ContentVisibility` Enum
**File**: `Sources/FluidTransitions/MatchedTransitions/ConditionalContent.swift`

Updated to support Picker/UI components:
```swift
public enum ContentVisibility: String, CaseIterable, Identifiable, Sendable {
    case sourceOnly = "Source Only"
    case destinationOnly = "Destination Only"
    case always = "Always"
    case never = "Never"
    
    public var id: String { rawValue }
}
```

## API Design

### Builder Pattern for Content

The API uses `@ViewBuilder` to accept custom content from users:

```swift
ExpandableCard(
    id: .myCard,
    namespace: namespace,
    isExpanded: $isExpanded
) { isExpanded in
    // User provides hero content
    VStack {
        Image(systemName: "star")
        Text("Title")
    }
} infoPanel: {
    // User provides info panel
    HStack {
        Button("Action 1") { }
        Button("Action 2") { }
    }
}
```

### Two Initializers

**1. With Info Panel:**
```swift
public init(
    id: TransitionID,
    namespace: Namespace.ID,
    isExpanded: Binding<Bool>,
    // ... configuration params ...
    @ViewBuilder heroContent: @escaping (Bool) -> HeroContent,
    @ViewBuilder infoPanel: @escaping () -> InfoPanel
)
```

**2. Without Info Panel:**
```swift
public init(
    id: TransitionID,
    namespace: Namespace.ID,
    isExpanded: Binding<Bool>,
    // ... configuration params ...
    @ViewBuilder heroContent: @escaping (Bool) -> HeroContent
) where InfoPanel == EmptyView
```

## Key Features

### 1. Hero Content Receives State
```swift
heroContent: { isExpanded in
    if isExpanded {
        Text("Expanded!")
            .font(.largeTitle)
    } else {
        Text("Tap me")
            .font(.caption)
    }
}
```

### 2. Flexible Info Panel Control
```swift
infoPanelAlignment: TransitionAlignment(source: .bottom, destination: .bottom)
infoPanelVisibility: .destinationOnly  // Only show when expanded
infoPanelSpacing: 16
```

### 3. Built-in Styling
```swift
backgroundGradient: [.blue, .purple, .indigo]
cornerRadius: (collapsed: 20, expanded: 32)
shadowRadius: (collapsed: 15, expanded: 30)
```

### 4. Scaling Support
```swift
heroIconScale: 1.5  // Icons scale to 1.5× when expanded
heroTextScale: 2.0  // Text scales to 2.0× when expanded
```

## Architecture Benefits

### Separation of Concerns

**Framework Layer (What)**:
- Expansion logic
- Layout management
- Animation coordination
- State management
- Styling system

**User Layer (Content)**:
- Hero content views
- Info panel views
- Specific designs
- Business logic

### Reusability

Users can now create expandable cards without:
- ❌ Manually managing `ZStack` hierarchies
- ❌ Writing overlay alignment logic
- ❌ Coordinating `matchedTransition` + `expansionContainer`
- ❌ Implementing background styling
- ❌ Managing info panel visibility

Instead:
- ✅ Provide content via builders
- ✅ Configure via parameters
- ✅ Get consistent behavior
- ✅ Focus on business logic

### Composability

The component works seamlessly with existing framework features:
- `TransitionID` for identification
- `TransitionNamespace` for coordination
- `ExpansionMode` for behavior
- `ExpansionTarget` for sizing
- `TransitionAlignment` for positioning
- `ContentVisibility` for conditional rendering

## Example: Before & After

### Before (Manual Implementation)

```swift
struct MyCard: View {
    @State private var isExpanded = false
    @TransitionNamespace var namespace
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [.blue, .purple],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.6)
            
            LinearGradient(
                colors: [.white.opacity(0.3), .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .cornerRadius(isExpanded ? 32 : 20)
        .shadow(
            color: .black.opacity(0.3),
            radius: isExpanded ? 30 : 15
        )
        .overlay {
            VStack {
                Image(systemName: "star")
                Text("Title")
            }
        }
        .overlay(alignment: .bottom) {
            if isExpanded {
                HStack {
                    Button("Like") { }
                    Button("Share") { }
                }
                .padding(16)
            }
        }
        .matchedTransition(id: .myCard, in: namespace)
        .expansionContainer(
            mode: .overlay,
            isExpanded: $isExpanded,
            target: .fullScreen
        )
        .onTapGesture {
            withAnimation {
                isExpanded.toggle()
            }
        }
    }
}
```

**Lines of code**: ~60+
**Complexity**: High
**Reusability**: Low
**Maintainability**: Medium

### After (Using ExpandableCard)

```swift
struct MyCard: View {
    @State private var isExpanded = false
    @TransitionNamespace var namespace
    
    var body: some View {
        ExpandableCard(
            id: .myCard,
            namespace: namespace,
            isExpanded: $isExpanded,
            expansionMode: .overlay,
            expansionTarget: .fullScreen,
            backgroundGradient: [.blue, .purple]
        ) { isExpanded in
            VStack {
                Image(systemName: "star")
                Text("Title")
            }
        } infoPanel: {
            HStack {
                Button("Like") { }
                Button("Share") { }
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

**Lines of code**: ~25
**Complexity**: Low
**Reusability**: High
**Maintainability**: High

## What's Still in Demo Layer

The demo app (`BasicMatchedTransition.swift`) retains:
- Configuration UI (settings sheet, sliders)
- Testing/debug tools (debug overlays, container controls)
- Dummy content for testing
- Specific example implementations

This is appropriate as these are **demo-specific concerns**, not reusable framework features.

## Next Steps

Potential future enhancements:
1. **Pre-built Hero Templates**: Common patterns like "icon + title + subtitle"
2. **Info Panel Presets**: Standard layouts like "action bar", "metadata row"
3. **Animation Customization**: Per-element animation curves
4. **Gesture Integration**: Built-in pan-to-dismiss
5. **State Interpolation**: Progress-based layouts (0.0 → 1.0)

## Documentation

Created comprehensive documentation:
- **API Reference**: `Documentation/ExpandableCardAPI.md`
- **Examples**: Multiple usage patterns
- **Best Practices**: Guidance on alignment, visibility, styling
- **Migration Guide**: How to move from manual implementation

## Testing

The framework builds successfully:
```
✅ Framework built successfully
✅ Demo app built successfully
```

All existing functionality preserved while adding new capabilities.

