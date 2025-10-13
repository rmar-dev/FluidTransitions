# Getting Started with FluidTransitions

Welcome to FluidTransitions! This guide will help you create beautiful, fluid animations in your SwiftUI apps.

## Installation

### Swift Package Manager

Add FluidTransitions to your project using Xcode:

1. Open your project in Xcode
2. Go to **File → Add Package Dependencies**
3. Enter the repository URL: `https://github.com/rmar-dev/FluidTransitions.git`
4. Select version `0.1.0` or later
5. Click **Add Package**

Or add it to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/rmar-dev/FluidTransitions.git", from: "0.1.0")
]
```

## Core Concepts

FluidTransitions is built on three core types:

### 1. TransitionID

Type-safe identifiers for matched views. Instead of using strings, you create strongly-typed IDs:

```swift
import FluidTransitions

// Use built-in identifiers
TransitionID.card
TransitionID.image
TransitionID.avatar

// Create custom identifiers
extension TransitionID {
    static let heroCard = TransitionID("hero-card")
    static let profileImage = TransitionID("profile-image")
}

// Use factory methods for dynamic IDs
TransitionID.item(0)           // For indexed items
TransitionID.item(uuid)        // For UUID-based items
TransitionID.prefixed("user", "card")  // For scoped identifiers
```

### 2. TransitionNamespace

A property wrapper that creates and manages SwiftUI namespaces:

```swift
struct ContentView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        // Use namespace with matchedGeometryEffect
        CardView()
            .matchedGeometryEffect(id: TransitionID.card, in: namespace)
    }
}
```

You can also inject namespaces via the environment:

```swift
struct ParentView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        ChildView()
            .transitionNamespace(namespace)  // Inject into environment
    }
}

struct ChildView: View {
    @Environment(\.transitionNamespace) var namespace
    
    var body: some View {
        if let namespace {
            CardView()
                .matchedGeometryEffect(id: .card, in: namespace)
        }
    }
}
```

### 3. TransitionState

An observable class for tracking transition progress:

```swift
struct ContentView: View {
    @State private var transitionState = TransitionState()
    
    var body: some View {
        VStack {
            Text("Progress: \(transitionState.progress)")
            Text("Velocity: \(transitionState.velocity)")
            Text("Status: \(transitionState.isAnimating ? "Animating" : "Idle")")
        }
        .transitionState(transitionState)
    }
}
```

## Your First Transition

Let's build a simple card expansion transition:

```swift
import SwiftUI
import FluidTransitions

struct CardTransitionView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if !isExpanded {
                // Collapsed state
                CompactCard()
                    .matchedGeometryEffect(
                        id: TransitionID.card,
                        in: namespace
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isExpanded = true
                        }
                    }
            } else {
                // Expanded state
                ExpandedCard()
                    .matchedGeometryEffect(
                        id: TransitionID.card,
                        in: namespace
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                    }
            }
        }
    }
}

struct CompactCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(.blue)
            .frame(width: 200, height: 100)
            .overlay {
                Text("Tap to expand")
                    .foregroundStyle(.white)
                    .font(.headline)
            }
    }
}

struct ExpandedCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.blue)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(40)
            .overlay {
                VStack {
                    Text("Expanded Card")
                        .font(.title)
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Text("Tap to collapse")
                        .foregroundStyle(.white.opacity(0.8))
                }
                .padding()
            }
    }
}
```

## Common Patterns

### List-to-Detail Transition

Animate from a list item to a detail view:

```swift
struct Product: Identifiable {
    let id: UUID
    let name: String
    let image: String
}

struct ProductListView: View {
    @TransitionNamespace var namespace
    @State private var selectedProduct: Product?
    
    let products: [Product] = [
        Product(id: UUID(), name: "Product 1", image: "photo"),
        Product(id: UUID(), name: "Product 2", image: "photo"),
    ]
    
    var body: some View {
        ScrollView {
            ForEach(products) { product in
                ProductCard(product: product)
                    .matchedGeometryEffect(
                        id: TransitionID.item(product.id),
                        in: namespace
                    )
                    .onTapGesture {
                        selectedProduct = product
                    }
            }
        }
        .fullScreenCover(item: $selectedProduct) { product in
            ProductDetailView(product: product)
                .matchedGeometryEffect(
                    id: TransitionID.item(product.id),
                    in: namespace
                )
        }
    }
}
```

### Multi-Element Transitions

Animate multiple elements together:

```swift
struct MultiElementView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if !isExpanded {
                VStack(spacing: 12) {
                    // Image
                    Circle()
                        .fill(.blue)
                        .frame(width: 60, height: 60)
                        .matchedGeometryEffect(id: .image, in: namespace)
                    
                    // Title
                    Text("Title")
                        .font(.headline)
                        .matchedGeometryEffect(id: .title, in: namespace)
                    
                    // Subtitle
                    Text("Subtitle")
                        .font(.caption)
                        .matchedGeometryEffect(id: .subtitle, in: namespace)
                }
                .onTapGesture { isExpanded = true }
            } else {
                VStack(spacing: 20) {
                    // Expanded image
                    Circle()
                        .fill(.blue)
                        .frame(width: 120, height: 120)
                        .matchedGeometryEffect(id: .image, in: namespace)
                    
                    VStack(spacing: 8) {
                        // Expanded title
                        Text("Title")
                            .font(.largeTitle)
                            .matchedGeometryEffect(id: .title, in: namespace)
                        
                        // Expanded subtitle
                        Text("Subtitle")
                            .font(.title3)
                            .matchedGeometryEffect(id: .subtitle, in: namespace)
                    }
                }
                .onTapGesture { isExpanded = false }
            }
        }
        .animation(.spring(), value: isExpanded)
    }
}
```

### Using TransitionState

Track and respond to transition progress:

```swift
struct StatefulTransitionView: View {
    @TransitionNamespace var namespace
    @State private var transitionState = TransitionState()
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            // Progress indicator
            ProgressView(value: transitionState.progress)
                .padding()
            
            Text("Progress: \(Int(transitionState.progress * 100))%")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            // Transitioning view
            ZStack {
                if !isExpanded {
                    CompactView()
                        .matchedGeometryEffect(id: .card, in: namespace)
                } else {
                    ExpandedView()
                        .matchedGeometryEffect(id: .card, in: namespace)
                }
            }
            .onTapGesture {
                transitionState.start()
                
                withAnimation(.spring()) {
                    isExpanded.toggle()
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    transitionState.complete()
                }
            }
            
            Spacer()
        }
        .transitionState(transitionState)
    }
}
```

## Advanced Usage

### Custom Transition IDs

Create semantic, domain-specific identifiers:

```swift
extension TransitionID {
    // User profile
    static let profileAvatar = TransitionID("profile-avatar")
    static let profileName = TransitionID("profile-name")
    static let profileBio = TransitionID("profile-bio")
    
    // Shopping cart
    static let cartIcon = TransitionID("cart-icon")
    static let cartBadge = TransitionID("cart-badge")
    
    // Factory methods for collections
    static func cartItem(_ id: String) -> TransitionID {
        TransitionID.prefixed("cart-item", id)
    }
}
```

### Configuration Presets

Use pre-configured transition styles:

```swift
// Quick transitions
let config = TransitionConfiguration.quick

// Dramatic, slow transitions
let config = TransitionConfiguration.dramatic

// Interactive gestures
let config = TransitionConfiguration.interactive

// Custom configuration
let config = TransitionConfiguration(
    properties: [.frame, .opacity, .scale],
    duration: 0.5,
    allowsInteraction: true,
    animation: .spring(response: 0.6, dampingFraction: 0.7)
)
```

## Best Practices

### 1. Use Type-Safe IDs

✅ **Good:**
```swift
extension TransitionID {
    static let heroCard = TransitionID("hero-card")
}

CardView()
    .matchedGeometryEffect(id: .heroCard, in: namespace)
```

❌ **Avoid:**
```swift
CardView()
    .matchedGeometryEffect(id: "hero-card", in: namespace)
```

### 2. Scope Your Namespaces

Create separate namespaces for independent transitions:

```swift
struct ComplexView: View {
    @TransitionNamespace var headerNamespace
    @TransitionNamespace var contentNamespace
    
    var body: some View {
        // Use separate namespaces for different transition groups
    }
}
```

### 3. Coordinate Multiple Elements

Use the same namespace for elements that should transition together:

```swift
VStack {
    Image(...)
        .matchedGeometryEffect(id: .image, in: namespace)
    
    Text(...)
        .matchedGeometryEffect(id: .title, in: namespace)
    
    Text(...)
        .matchedGeometryEffect(id: .subtitle, in: namespace)
}
```

### 4. Handle Optional Namespaces

When using environment injection, handle nil cases:

```swift
struct ChildView: View {
    @Environment(\.transitionNamespace) var namespace
    
    var body: some View {
        if let namespace {
            CardView()
                .matchedGeometryEffect(id: .card, in: namespace)
        } else {
            CardView() // Fallback without transition
        }
    }
}
```

## Debugging Tips

### Visual Debugging

SwiftUI provides debug overlays for matched geometry effects:

```swift
CardView()
    .matchedGeometryEffect(id: .card, in: namespace, isSource: true)
    .border(.red) // Visualize source view
    
ExpandedCardView()
    .matchedGeometryEffect(id: .card, in: namespace, isSource: false)
    .border(.blue) // Visualize destination view
```

### Common Issues

**Issue: Transition not working**
- Ensure both views use the same `TransitionID`
- Verify both views share the same namespace
- Check that views are in mutually exclusive conditional branches

**Issue: Jerky animation**
- Use appropriate spring parameters
- Ensure views have similar aspect ratios
- Consider using `.frame()` modifiers consistently

**Issue: Wrong element transitioning**
- Verify `TransitionID` uniqueness
- Check for ID collisions in dynamic lists
- Use `.item(id)` for collection items

## Next Steps

- Explore the [Examples](../Examples/) directory for complete projects
- Read the [API Documentation](https://rmar-dev.github.io/FluidTransitions/documentation/fluidtransitions/)
- Check out [Advanced Patterns](AdvancedPatterns.md) for complex scenarios

## Need Help?

- 📖 [Full Documentation](https://rmar-dev.github.io/FluidTransitions/documentation/fluidtransitions/)
- 🐛 [Report Issues](https://github.com/rmar-dev/FluidTransitions/issues)
- 💬 [Discussions](https://github.com/rmar-dev/FluidTransitions/discussions)
- 📧 Email: support@fluidtransitions.dev

Happy animating! 🎉

