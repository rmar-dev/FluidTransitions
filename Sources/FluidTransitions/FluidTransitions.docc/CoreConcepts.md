# Core Concepts

Understand the fundamental building blocks of FluidTransitions.

## Overview

FluidTransitions is built on three core types that work together to create seamless animations.

## TransitionID

``TransitionID`` provides compile-time safety for view identifiers:

```swift
// Built-in identifiers
.card, .image, .avatar, .background

// Custom identifiers
extension TransitionID {
    static let heroImage = TransitionID("hero-image")
}

// Dynamic identifiers
TransitionID.item(0)
TransitionID.item(uuid)
TransitionID.prefixed("user", "card")
```

### Benefits

- **Type Safety** - Catch errors at compile time
- **Autocomplete** - IDE suggestions for available IDs
- **Refactoring** - Safe to rename and reorganize
- **Documentation** - Self-documenting identifier names

## TransitionNamespace

``TransitionNamespace`` wraps SwiftUI's `@Namespace` for easier management:

```swift
struct MyView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        CardView()
            .matchedGeometryEffect(id: .card, in: namespace)
    }
}
```

### Environment Injection

Share namespaces across view hierarchies:

```swift
ParentView()
    .transitionNamespace(namespace)

// In child:
@Environment(\.transitionNamespace) var namespace
```

## TransitionState

``TransitionState`` tracks transition progress and lifecycle:

```swift
@State private var state = TransitionState()

// Lifecycle
state.start()
state.update(progress: 0.5)
state.complete()
state.cancel()
state.reset()

// Properties
state.isAnimating
state.progress
state.velocity
state.direction
state.didComplete
state.wasCancelled
```

### Observable Updates

TransitionState is `@Observable`, so views automatically update:

```swift
Text("Progress: \(state.progress)")
```

## How They Work Together

Combine all three for complete control:

```swift
struct AdvancedView: View {
    @TransitionNamespace var namespace
    @State private var state = TransitionState()
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            ProgressView(value: state.progress)
            
            ZStack {
                if !isExpanded {
                    CompactView()
                        .matchedGeometryEffect(
                            id: TransitionID.card,
                            in: namespace
                        )
                } else {
                    ExpandedView()
                        .matchedGeometryEffect(
                            id: TransitionID.card,
                            in: namespace
                        )
                }
            }
            .onTapGesture {
                state.start()
                withAnimation { isExpanded.toggle() }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    state.complete()
                }
            }
        }
        .transitionState(state)
    }
}
```

## See Also

- ``TransitionID``
- ``TransitionNamespace``
- ``TransitionState``
- ``TransitionConfiguration``

