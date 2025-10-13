# Matched Transitions Guide

FluidTransitions provides a simplified, type-safe API for SwiftUI's `matchedGeometryEffect` that makes creating smooth transitions between views effortless.

## Table of Contents

- [Overview](#overview)
- [Basic Usage](#basic-usage)
- [Multiple Matched Elements](#multiple-matched-elements)
- [Environment Injection](#environment-injection)
- [Property Control](#property-control)
- [Debug Visualization](#debug-visualization)
- [Advanced Patterns](#advanced-patterns)
- [Best Practices](#best-practices)
- [API Reference](#api-reference)

---

## Overview

The `.matchedTransition()` modifier simplifies SwiftUI's matched geometry effect by:

- **Type-safe identifiers** - Use `TransitionID` for compile-time safety
- **Cleaner API** - Less boilerplate than raw `matchedGeometryEffect`
- **Property control** - Fine-tune which properties animate
- **Environment support** - Share namespaces across view hierarchies
- **Debug tools** - Visual debugging with `.debugTransitions()`

### Why Use Matched Transitions?

Matched transitions create smooth animations where views appear to morph from one state to another. This is perfect for:

- Card expansions (list to detail)
- Photo gallery zoom
- Navigation transitions
- Modal presentations
- Complex multi-element transitions

---

## Basic Usage

### Simple Card Expansion

The most basic use case - expanding a card from compact to full screen:

```swift
import SwiftUI
import FluidTransitions

struct CardExpansionView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if isExpanded {
                expandedCard
            } else {
                compactCard
            }
        }
        .onTapGesture {
            withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                isExpanded.toggle()
            }
        }
    }
    
    var compactCard: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.blue.gradient)
            .frame(width: 200, height: 120)
            .matchedTransition(id: .card, in: namespace)
    }
    
    var expandedCard: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.blue.gradient)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .matchedTransition(id: .card, in: namespace)
    }
}
```

### Key Points

1. **@TransitionNamespace** - Creates a namespace for matched views
2. **Same ID** - Both views use `.card` identifier
3. **withAnimation** - Wrap state changes in animation block
4. **Conditional rendering** - Show different views based on state

---

## Multiple Matched Elements

Animate multiple elements together to create complex, coordinated transitions.

### Example: Profile Card

```swift
struct ProfileCard: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        if isExpanded {
            expandedView
        } else {
            compactView
        }
    }
    
    var compactView: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(.blue.gradient)
                .frame(width: 50, height: 50)
                .matchedTransition(id: .image, in: namespace)
            
            VStack(alignment: .leading) {
                // Name
                Text("John Doe")
                    .font(.headline)
                    .matchedTransition(id: .title, in: namespace)
                
                // Bio
                Text("iOS Developer")
                    .font(.caption)
                    .matchedTransition(id: .subtitle, in: namespace)
            }
        }
        .padding()
        .background(.thinMaterial)
        .cornerRadius(12)
    }
    
    var expandedView: some View {
        VStack(spacing: 20) {
            // Avatar (larger)
            Circle()
                .fill(.blue.gradient)
                .frame(width: 120, height: 120)
                .matchedTransition(id: .image, in: namespace)
            
            // Name (larger)
            Text("John Doe")
                .font(.largeTitle.bold())
                .matchedTransition(id: .title, in: namespace)
            
            // Bio (larger)
            Text("iOS Developer")
                .font(.title3)
                .matchedTransition(id: .subtitle, in: namespace)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.thinMaterial)
    }
}
```

### Using Unique IDs

Each matched view needs a unique `TransitionID`:

```swift
// Built-in identifiers
.matchedTransition(id: .image, in: namespace)
.matchedTransition(id: .title, in: namespace)
.matchedTransition(id: .subtitle, in: namespace)

// Dynamic identifiers
.matchedTransition(id: .item(index), in: namespace)
.matchedTransition(id: .item(uuid), in: namespace)

// Custom identifiers
extension TransitionID {
    static let profileBanner = TransitionID("profile-banner")
}
```

---

## Environment Injection

Share namespaces across view hierarchies without explicit parameter passing.

### Parent-Child Pattern

```swift
struct ParentView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        VStack {
            ChildView()
                .transitionNamespace(namespace)
        }
    }
}

struct ChildView: View {
    var body: some View {
        Text("Hello World")
            .matchedTransition(id: .greeting)  // ✅ Uses namespace from environment
    }
}
```

### Nested Hierarchies

Environment namespaces propagate through the view hierarchy:

```swift
struct RootView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        VStack {
            MiddleView()
        }
        .transitionNamespace(namespace)
    }
}

struct MiddleView: View {
    var body: some View {
        DeepChildView()  // Inherits namespace
    }
}

struct DeepChildView: View {
    var body: some View {
        Rectangle()
            .matchedTransition(id: .card)  // ✅ Still works
    }
}
```

### Accessing Environment Namespace

If you need to access the namespace directly:

```swift
struct CustomView: View {
    @Environment(\.transitionNamespace) var namespace
    
    var body: some View {
        if let namespace {
            Rectangle()
                .matchedTransition(id: .card, in: namespace)
        } else {
            Rectangle()  // Fallback when no namespace
        }
    }
}
```

---

## Property Control

Control which properties participate in the matched transition.

### Available Properties

```swift
// Animate frame (position + size)
.matchedTransition(id: .card, in: namespace, properties: .frame)

// Animate position only
.matchedTransition(id: .card, in: namespace, properties: .position)

// Animate size only
.matchedTransition(id: .card, in: namespace, properties: .size)

// Combine multiple properties
.matchedTransition(id: .card, in: namespace, properties: [.position, .size])

// Default (frame + opacity)
.matchedTransition(id: .card, in: namespace, properties: .default)

// All available properties
.matchedTransition(id: .card, in: namespace, properties: .all)
```

### Property Examples

**Position-only animation:**
```swift
Circle()
    .matchedTransition(id: .dot, in: namespace, properties: .position)
// Size stays constant, only position animates
```

**Size-only animation:**
```swift
Rectangle()
    .matchedTransition(id: .card, in: namespace, properties: .size)
// Position stays constant, only size animates
```

**Combined properties:**
```swift
Image("photo")
    .matchedTransition(
        id: .photo,
        in: namespace,
        properties: [.frame, .opacity, .scale]
    )
```

---

## Debug Visualization

Visual debugging tools to help understand and troubleshoot transitions.

### Basic Debug Mode

```swift
CardView()
    .matchedTransition(id: .card, in: namespace)
    .debugTransitions()
```

This shows:
- 🟢 Boundary rectangle around the view
- 🏷️ "Debug" label at top-left
- 📏 View dimensions at bottom-right

### Debug with ID Display

```swift
CardView()
    .matchedTransition(id: .card, in: namespace)
    .debugTransition(id: .card)
```

This shows:
- The actual TransitionID in the label
- Helps identify which views are matched together

### Custom Debug Options

```swift
CardView()
    .matchedTransition(id: .card, in: namespace)
    .debugTransitions(
        showIDs: true,          // Show ID labels
        showBounds: true,       // Show boundary rectangles
        showAnchor: true,       // Show anchor point
        color: .green           // Custom debug color
    )
```

### Toggle Debug Mode

```swift
struct DebugExample: View {
    @TransitionNamespace var namespace
    @State private var showDebug = false
    
    var body: some View {
        VStack {
            Toggle("Debug Mode", isOn: $showDebug)
            
            CardView()
                .matchedTransition(id: .card, in: namespace)
                .if(showDebug) { view in
                    view.debugTransition(id: .card, color: .red)
                }
        }
    }
}

// Helper extension
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
```

---

## Advanced Patterns

### List-to-Detail Transition

```swift
struct Product: Identifiable {
    let id = UUID()
    let name: String
}

struct ProductList: View {
    @TransitionNamespace var namespace
    @State private var selectedProduct: Product?
    
    let products = [
        Product(name: "iPhone"),
        Product(name: "iPad"),
        Product(name: "Mac")
    ]
    
    var body: some View {
        List(products) { product in
            ProductRow(product: product)
                .matchedTransition(id: .item(product.id), in: namespace)
                .onTapGesture {
                    withAnimation(.spring()) {
                        selectedProduct = product
                    }
                }
        }
        .fullScreenCover(item: $selectedProduct) { product in
            ProductDetail(product: product)
                .matchedTransition(id: .item(product.id), in: namespace)
        }
    }
}
```

### NavigationStack Integration

```swift
struct NavExample: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        NavigationStack {
            List(0..<10) { index in
                NavigationLink(value: index) {
                    CardView(index: index)
                        .matchedTransition(id: .item(index), in: namespace)
                }
            }
            .navigationDestination(for: Int.self) { index in
                DetailView(index: index)
                    .matchedTransition(id: .item(index), in: namespace)
            }
        }
    }
}
```

### Photo Gallery Grid

```swift
struct PhotoGallery: View {
    @TransitionNamespace var namespace
    @State private var selectedPhoto: Photo?
    
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    
    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(photos) { photo in
                    PhotoThumbnail(photo: photo)
                        .matchedTransition(id: .item(photo.id), in: namespace)
                        .onTapGesture {
                            withAnimation(.spring()) {
                                selectedPhoto = photo
                            }
                        }
                }
            }
        }
        .fullScreenCover(item: $selectedPhoto) { photo in
            PhotoDetail(photo: photo)
                .matchedTransition(id: .item(photo.id), in: namespace)
        }
    }
}
```

---

## Best Practices

### ✅ Do's

**Use meaningful IDs:**
```swift
// Good
extension TransitionID {
    static let profileAvatar = TransitionID("profile-avatar")
    static let coverPhoto = TransitionID("cover-photo")
}

// Avoid
let id = TransitionID("x")  // Too vague
```

**Wrap state changes in withAnimation:**
```swift
withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
    isExpanded.toggle()
}
```

**Use environment injection for deep hierarchies:**
```swift
ParentView()
    .transitionNamespace(namespace)
```

**Test with debug visualization:**
```swift
.debugTransition(id: .card, color: .red)
```

### ❌ Don'ts

**Don't reuse IDs for different transitions:**
```swift
// Bad - both use .card but are unrelated
View1().matchedTransition(id: .card, in: namespace1)
View2().matchedTransition(id: .card, in: namespace2)  // Different namespace!
```

**Don't forget the animation wrapper:**
```swift
// Bad - transition won't animate
isExpanded.toggle()

// Good
withAnimation(.spring()) {
    isExpanded.toggle()
}
```

**Don't use matched transitions for static content:**
```swift
// Bad - no animation needed
Text("Static Label")
    .matchedTransition(id: .label, in: namespace)
```

### Performance Tips

1. **Use LazyVStack/LazyHStack** for long lists
2. **Limit simultaneous transitions** to ~10 elements max
3. **Prefer `.frame` over `.all` properties** when possible
4. **Use `.position` or `.size`** separately if you don't need both

---

## API Reference

### View Modifiers

#### matchedTransition(id:in:properties:anchor:isSource:)

```swift
func matchedTransition(
    id: TransitionID,
    in namespace: Namespace.ID,
    properties: FluidTransitionProperties = .frame,
    anchor: UnitPoint = .center,
    isSource: Bool = true
) -> some View
```

Applies a matched geometry effect to this view.

**Parameters:**
- `id`: Unique identifier for this transition
- `namespace`: The namespace for matched views
- `properties`: Properties to match (default: `.frame`)
- `anchor`: Anchor point for the transition (default: `.center`)
- `isSource`: Whether this view is the source (default: `true`)

#### matchedTransition(id:properties:anchor:isSource:)

```swift
func matchedTransition(
    id: TransitionID,
    properties: FluidTransitionProperties = .frame,
    anchor: UnitPoint = .center,
    isSource: Bool = true
) -> some View
```

Applies matched transition using namespace from environment.

#### debugTransitions(showIDs:showBounds:showAnchor:color:)

```swift
func debugTransitions(
    showIDs: Bool = true,
    showBounds: Bool = true,
    showAnchor: Bool = false,
    color: Color = .red
) -> some View
```

Enables debug visualization for matched transitions.

#### debugTransition(id:showBounds:showAnchor:color:)

```swift
func debugTransition(
    id: TransitionID,
    showBounds: Bool = true,
    showAnchor: Bool = false,
    color: Color = .red
) -> some View
```

Enables debug visualization with the transition ID displayed.

#### transitionNamespace(_:)

```swift
func transitionNamespace(_ namespace: Namespace.ID) -> some View
```

Injects a transition namespace into the environment for child views.

### Property Wrappers

#### @TransitionNamespace

```swift
@TransitionNamespace var namespace
```

Creates and manages a SwiftUI Namespace for transitions.

### Types

#### TransitionID

Type-safe identifier for matched view transitions.

```swift
// Creation
let id = TransitionID("custom-id")
let id: TransitionID = "string-literal"

// Common identifiers
TransitionID.card
TransitionID.image
TransitionID.title
TransitionID.subtitle

// Factory methods
TransitionID.item(42)
TransitionID.item(uuid)
TransitionID.prefixed("profile", "avatar")
```

#### FluidTransitionProperties

Option set for specifying which properties to animate.

```swift
.frame       // Position + size together
.position    // Position only
.size        // Size only
.opacity     // Opacity
.scale       // Scale transform
.rotation    // Rotation
.default     // frame + opacity
.all         // All properties
```

---

## Troubleshooting

### Transition Not Animating

**Problem:** Views change but don't animate smoothly.

**Solutions:**
1. Ensure both views have the same `TransitionID`
2. Wrap state change in `withAnimation { }`
3. Check that both views exist in the same namespace
4. Verify views are in the view hierarchy when transition starts

### Wrong View Animating

**Problem:** Different view animates than expected.

**Solutions:**
1. Use `.debugTransition(id:)` to visualize which views are matched
2. Ensure IDs are unique across the namespace
3. Check that the correct namespace is being used

### Performance Issues

**Problem:** Animations are janky or slow.

**Solutions:**
1. Reduce number of simultaneous transitions
2. Use simpler animations (`.easeInOut` instead of `.spring`)
3. Simplify view hierarchies
4. Use `.position` or `.size` instead of `.all`

### Environment Namespace Not Found

**Problem:** Warning "Transition namespace not found in environment"

**Solutions:**
1. Ensure parent view calls `.transitionNamespace(namespace)`
2. Check view hierarchy - namespace must be injected above usage
3. Use explicit namespace parameter if environment injection isn't suitable

---

## Migration from Raw SwiftUI

### Before (Raw SwiftUI)

```swift
struct OldWay: View {
    @Namespace private var namespace
    @State private var isExpanded = false
    
    var body: some View {
        if isExpanded {
            Rectangle()
                .matchedGeometryEffect(
                    id: "card-id",
                    in: namespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: false
                )
        } else {
            Circle()
                .matchedGeometryEffect(
                    id: "card-id",
                    in: namespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: true
                )
        }
    }
}
```

### After (FluidTransitions)

```swift
struct NewWay: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        if isExpanded {
            Rectangle()
                .matchedTransition(id: .card, in: namespace)
        } else {
            Circle()
                .matchedTransition(id: .card, in: namespace)
        }
    }
}
```

**Benefits:**
- ✅ Type-safe IDs (`.card` instead of `"card-id"`)
- ✅ Shorter syntax
- ✅ Better defaults
- ✅ Environment injection support
- ✅ Debug tools built-in

---

## Next Steps

- Explore [Animation System](Animations.md) for custom timing curves
- Check out [Interactive Gestures](InteractiveGestures.md) for gesture-driven transitions
- See [Advanced Patterns](CommonPatterns.md) for complex use cases

---

**Need Help?**
- 📖 [Full API Documentation](https://rmar-dev.github.io/FluidTransitions/)
- 💬 [GitHub Discussions](https://github.com/rmar-dev/FluidTransitions/discussions)
- 🐛 [Report Issues](https://github.com/rmar-dev/FluidTransitions/issues)


