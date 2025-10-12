# ``FluidTransitions``

A modern, type-safe animation framework for SwiftUI that makes building fluid, interactive transitions effortless.

## Overview

FluidTransitions extends SwiftUI's `matchedGeometryEffect` with a declarative, composable API that handles the complexity of custom transitions while maintaining type safety and performance.

### Key Features

- **Type-Safe IDs** - Compile-time safety with ``TransitionID``
- **Declarative API** - SwiftUI-native syntax
- **Zero Dependencies** - Pure SwiftUI implementation
- **Well-Tested** - >90% code coverage
- **Performant** - Optimized for 60fps animations
- **Interactive** - Built-in gesture support

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:CoreConcepts>
- <doc:CommonPatterns>

### Core Types

- ``TransitionID``
- ``TransitionNamespace``
- ``TransitionState``

### Protocols

- ``TransitionModifier``
- ``AnimationStyle``
- ``GestureHandler``

### Configuration

- ``TransitionConfiguration``
- ``TransitionProperties``
- ``AnimationTiming``
- ``AnimationEasing``

### Environment Values

- ``SwiftUI/EnvironmentValues/transitionNamespace``
- ``SwiftUI/EnvironmentValues/transitionState``

### View Modifiers

- ``SwiftUI/View/transitionNamespace(_:)``
- ``SwiftUI/View/transitionState(_:)``

