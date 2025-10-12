# Getting Started

Learn how to add FluidTransitions to your project and create your first animated transition.

## Installation

Add FluidTransitions to your project using Swift Package Manager:

```swift
dependencies: [
    .package(url: "https://github.com/rmar-dev/FluidTransitions.git", from: "0.1.0")
]
```

## Your First Transition

Create a simple card expansion animation:

```swift
import SwiftUI
import FluidTransitions

struct CardTransitionView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if !isExpanded {
                CompactCard()
                    .matchedGeometryEffect(
                        id: TransitionID.card,
                        in: namespace
                    )
                    .onTapGesture { isExpanded = true }
            } else {
                ExpandedCard()
                    .matchedGeometryEffect(
                        id: TransitionID.card,
                        in: namespace
                    )
                    .onTapGesture { isExpanded = false }
            }
        }
        .animation(.spring(), value: isExpanded)
    }
}
```

## Core Components

FluidTransitions provides three essential types:

### TransitionID

Type-safe identifiers for matched views:

```swift
// Use built-in identifiers
TransitionID.card
TransitionID.image
TransitionID.avatar

// Create custom identifiers
extension TransitionID {
    static let heroCard = TransitionID("hero-card")
}
```

### TransitionNamespace

Property wrapper for managing namespaces:

```swift
@TransitionNamespace var namespace
```

### TransitionState

Observable state for tracking progress:

```swift
@State private var transitionState = TransitionState()
```

## Next Steps

- Explore ``TransitionID`` for type-safe identifiers
- Learn about ``TransitionNamespace`` for namespace management
- Discover ``TransitionState`` for progress tracking

