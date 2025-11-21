# CLAUDE.md - FluidTransitions

This file provides guidance for working with the FluidTransitions SwiftUI animation framework.

## Project Overview

FluidTransitions is a modern, type-safe animation framework for SwiftUI that simplifies building fluid, interactive transitions. It extends SwiftUI's `matchedGeometryEffect` with a declarative, composable API.

**Key Features:**
- Type-safe transition IDs with `TransitionID`
- Declarative `.matchedTransition()` modifier
- Interactive gestures (swipe to dismiss, edge navigation)
- View geometry system (screen size, safe areas)
- Debug visualization tools
- Zero external dependencies
- >90% test coverage

## Architecture

### Project Structure

```
FluidTransitions/
├── Sources/
│   └── FluidTransitions/
│       ├── Core/                   # Core framework types
│       │   ├── TransitionID.swift
│       │   ├── TransitionNamespace.swift
│       │   └── TransitionState.swift
│       ├── MatchedTransitions/     # Matched geometry effects
│       │   ├── MatchedTransitionModifier.swift
│       │   ├── Properties.swift
│       │   └── ...
│       ├── InteractiveGestures/    # Gesture recognizers
│       │   ├── InteractiveDismiss.swift
│       │   ├── InteractiveNavigation.swift
│       │   └── ...
│       ├── FluidTransitions.docc/  # DocC documentation
│       └── FluidTransitions.swift  # Public API exports
├── Tests/
│   └── FluidTransitionsTests/
│       ├── Core/                   # Core type tests
│       ├── MatchedTransitions/     # Transition tests
│       ├── Integration/            # Integration tests
│       └── Performance/            # Performance tests
├── DemoApp/                        # Example application
│   ├── BasicMatchedTransition/
│   ├── ListToDetailExample/
│   ├── PhotoGalleryExample/
│   └── ...
├── Examples/                       # Code examples
├── Documentation/                  # Markdown docs
├── Package.swift                   # Swift Package manifest
└── dev.sh                         # Development helper script
```

### Swift Package Configuration

- **Platforms:** iOS 16+, macOS 13+
- **Swift Version:** 5.9+
- **Dependencies:** None (pure SwiftUI)
- **Products:** FluidTransitions library
- **Targets:** FluidTransitions (main), FluidTransitionsTests

## Core Concepts

### 1. TransitionID

Type-safe identifiers for matching views:

```swift
// Built-in identifiers
TransitionID.card
TransitionID.image
TransitionID.background
TransitionID.title

// Factory methods for dynamic IDs
TransitionID.item(42)              // Int-based
TransitionID.item(uuid)            // UUID-based
TransitionID.item("product-123")   // String-based

// Custom identifiers
extension TransitionID {
    static let heroImage = TransitionID("hero-image")
    static let profileAvatar = TransitionID("profile-avatar")
}

// String literal support
let id: TransitionID = "custom-id"
```

**Key Characteristics:**
- Hashable and Equatable
- ExpressibleByStringLiteral
- Compile-time type safety
- Namespace isolation

### 2. TransitionNamespace

Property wrapper around SwiftUI's `Namespace.ID`:

```swift
// Declare in view
@TransitionNamespace var namespace

// Use in matched transition
.matchedTransition(id: .card, in: namespace)

// Inject into environment
ChildView()
    .transitionNamespace(namespace)

// Access from environment in child views
@Environment(\.transitionNamespace) var namespace
```

**Best Practices:**
- Create one namespace per transition group
- Share namespaces only between related views
- Inject via environment for deep hierarchies
- Don't share across unrelated transitions

### 3. Matched Transition Modifier

The core API for creating transitions:

```swift
// Basic usage
.matchedTransition(id: .card, in: namespace)

// With specific properties
.matchedTransition(
    id: .card,
    in: namespace,
    properties: .position  // or .size, .frame, .default
)

// With custom animation
.matchedTransition(
    id: .card,
    in: namespace,
    animation: .spring(response: 0.6, dampingFraction: 0.8)
)

// Environment-based (no explicit namespace)
.matchedTransition(id: .card)  // Uses environment namespace
```

**Property Options:**
- `.position` - Animate position only
- `.size` - Animate size only
- `.frame` - Animate position + size together
- `.default` - Frame + opacity (recommended)

### 4. Expansion Container

Controls how expanded views behave:

```swift
.expansionContainer(
    mode: .overlay,              // .pushContent or .overlay
    isExpanded: $isExpanded,
    dimBackground: true,         // Dim background when expanded
    showCloseButton: true,       // Show close button
    closeButtonPosition: .topTrailing,
    onDismiss: { isExpanded = false }
)
```

**Modes:**
- `.pushContent` - Expanded view pushes surrounding content
- `.overlay` - Expanded view overlays on top (modal-like)

### 5. Interactive Gestures

Native iOS-style gesture recognizers:

**Swipe to Dismiss:**
```swift
.interactiveDismiss(
    isPresented: $isPresented,
    direction: .down,           // .up, .down, .left, .right
    threshold: 0.3,             // Dismiss threshold (0-1)
    showIndicator: true,        // Visual indicator
    hapticFeedback: true        // Haptic feedback
)
```

**Edge Swipe Navigation:**
```swift
.interactiveNavigation(
    onBack: {
        // Handle back gesture (left edge swipe)
    },
    onForward: {
        // Handle forward gesture (right edge swipe)
    },
    edgeWidth: 50,              // Recognition edge width
    showBackIndicator: true
)
```

**Gesture Recognition:**
- Velocity-based detection (minimum 200 pts/sec)
- Visual feedback with scaling
- Haptic feedback on dismiss/navigation
- Conflict resolution with ScrollView

### 6. View Geometry System

Type-safe geometry access without deprecation warnings:

```swift
// Provide screen size to app
ScreenSizeProvider {
    ContentView()
}

// Access screen size in any view
@Environment(\.screenSize) var screenSize

Text("Screen: \(screenSize.width) × \(screenSize.height)")

// Read view geometry
.readGeometry { geometry in
    // ViewDimensions type with:
    // - size: CGSize
    // - safeArea: EdgeInsets
    // - isFullScreen: Bool
    // - relativeFrame(in:): CGRect

    if geometry.isFullScreen {
        FullScreenLayout()
    }
}
```

**Key Features:**
- No `UIScreen.main` deprecation warnings
- Environment-based screen size access
- Type-safe `ViewDimensions` struct
- Safe area calculations
- Relative positioning support

### 7. Debug Visualization

Visual debugging tools:

```swift
// Debug all matched transitions in view
.debugTransitions()

// Debug specific transition with options
.debugTransition(
    id: .card,
    showBounds: true,      // Show bounding box
    showID: true,          // Show transition ID label
    color: .green,         // Border color
    lineWidth: 2.0
)
```

**Debug Features:**
- Colored bounding boxes
- Transition ID labels
- Performance metrics
- Layout inspection
- Only active in DEBUG builds

## Development Commands

### Using dev.sh Helper Script

```bash
# Open demo app in Xcode
./dev.sh demo

# Build framework and demo app
./dev.sh build

# Run all tests
./dev.sh test

# Clean build artifacts
./dev.sh clean

# Open package in Xcode
./dev.sh package
```

### Swift Package Manager Commands

```bash
# Build the framework
swift build

# Build for release
swift build -c release

# Run tests
swift test

# Run tests with coverage
swift test --enable-code-coverage

# Run specific test
swift test --filter TransitionIDTests

# Run with verbose output
swift test -v

# Generate documentation
swift package generate-documentation

# Clean build artifacts
rm -rf .build
```

### Xcode Integration

```bash
# Open Package.swift in Xcode
open Package.swift

# Or use dev.sh
./dev.sh package
```

### Linting

```bash
# Install SwiftLint (if needed)
brew install swiftlint

# Run linter
swiftlint

# Auto-fix issues
swiftlint --fix

# Run on specific path
swiftlint lint --path Sources/
```

## Testing

### Test Structure

Tests are organized by feature:

```
Tests/FluidTransitionsTests/
├── Core/                      # Core type tests
│   ├── TransitionIDTests.swift
│   ├── TransitionNamespaceTests.swift
│   └── TransitionStateTests.swift
├── MatchedTransitions/        # Transition behavior tests
│   ├── MatchedTransitionModifierTests.swift
│   └── PropertiesTests.swift
├── Integration/               # Full flow tests
│   └── IntegrationTests.swift
└── Performance/               # Performance benchmarks
    └── PerformanceTests.swift
```

### Writing Tests

**XCTest Pattern:**
```swift
import XCTest
@testable import FluidTransitions

final class TransitionIDTests: XCTestCase {
    func testEquality() {
        let id1 = TransitionID("card")
        let id2 = TransitionID("card")
        let id3 = TransitionID("image")

        XCTAssertEqual(id1, id2)
        XCTAssertNotEqual(id1, id3)
    }

    func testStringLiteral() {
        let id: TransitionID = "card"
        XCTAssertEqual(id, TransitionID("card"))
    }
}
```

**ViewInspector for View Tests:**
```swift
import ViewInspector

func testMatchedTransitionModifier() throws {
    let view = Text("Hello")
        .matchedTransition(id: .card, in: namespace)

    // Inspect view hierarchy
    let text = try view.inspect().text()
    XCTAssertEqual(try text.string(), "Hello")
}
```

### Running Tests

```bash
# All tests
swift test

# Specific test class
swift test --filter TransitionIDTests

# Specific test method
swift test --filter TransitionIDTests/testEquality

# With coverage
swift test --enable-code-coverage

# Verbose output
swift test -v
```

### Coverage Goals

- **Target:** >90% code coverage
- **Critical paths:** 100% coverage
- **UI components:** >80% coverage
- **Performance tests:** Baseline benchmarks

## Common Development Tasks

### Adding a New Transition Effect

1. **Create Modifier File** (`Sources/FluidTransitions/MatchedTransitions/`)
   ```swift
   public extension View {
       func customTransition(id: TransitionID, in namespace: TransitionNamespace) -> some View {
           modifier(CustomTransitionModifier(id: id, namespace: namespace))
       }
   }

   struct CustomTransitionModifier: ViewModifier {
       let id: TransitionID
       let namespace: TransitionNamespace

       func body(content: Content) -> some View {
           content
               .matchedGeometryEffect(id: id, in: namespace.id)
               // Custom modifications
       }
   }
   ```

2. **Add Tests** (`Tests/FluidTransitionsTests/MatchedTransitions/`)
   ```swift
   final class CustomTransitionTests: XCTestCase {
       func testCustomTransition() {
           // Test implementation
       }
   }
   ```

3. **Add Documentation**
   - Update `FluidTransitions.docc`
   - Add code examples
   - Document parameters and behavior

4. **Create Demo** (`DemoApp/`)
   - Add example view demonstrating usage
   - Show best practices

### Adding a New Transition ID

```swift
// In Sources/FluidTransitions/Core/TransitionID.swift

extension TransitionID {
    /// Identifier for hero image transitions
    public static let heroImage = TransitionID("hero-image")

    /// Factory for product item identifiers
    public static func product(_ id: String) -> TransitionID {
        TransitionID("product-\(id)")
    }
}
```

### Creating a Demo Example

1. **Add View to DemoApp** (`DemoApp/Examples/`)
   ```swift
   struct MyNewExample: View {
       @TransitionNamespace var namespace
       @State private var isExpanded = false

       var body: some View {
           // Implementation
       }
   }
   ```

2. **Add to Navigation**
   - Update `ContentView.swift` in DemoApp
   - Add navigation link

3. **Document**
   - Add comments explaining the pattern
   - Note any gotchas or best practices

## API Design Patterns

### Property Wrapper Pattern

Use `@TransitionNamespace` instead of raw `@Namespace`:

```swift
// ✅ Preferred
@TransitionNamespace var namespace

// ❌ Avoid
@Namespace var namespace
```

### Environment Injection Pattern

For deep hierarchies, inject namespace via environment:

```swift
// Parent
ParentView()
    .transitionNamespace(namespace)

// Child (deep in hierarchy)
@Environment(\.transitionNamespace) var namespace
```

### ViewModifier Pattern

All transitions are ViewModifiers for composability:

```swift
struct MyTransition: ViewModifier {
    func body(content: Content) -> some View {
        content
            .matchedTransition(id: .card, in: namespace)
            .animation(.spring())
    }
}
```

## Best Practices

### Performance

- Minimize number of matched elements (< 10 per transition)
- Use `.position` or `.size` instead of `.frame` when possible
- Avoid animating large images (resize beforehand)
- Profile with Instruments (Time Profiler)
- Target 60fps (16ms per frame)

### Animation Timing

**Recommended springs:**
```swift
// Quick transition (0.3s)
.spring(response: 0.3, dampingFraction: 0.8)

// Standard transition (0.5s)
.spring(response: 0.5, dampingFraction: 0.8)

// Slow, bouncy transition (0.8s)
.spring(response: 0.8, dampingFraction: 0.6)
```

**Use `withAnimation`:**
```swift
withAnimation(.spring()) {
    isExpanded.toggle()
}
```

### State Management

- Keep transition state in `@State` or `@StateObject`
- Use `@Binding` for parent-child coordination
- Avoid `@Published` in ObservableObject (causes extra renders)

### Namespace Scope

- One namespace per logical transition group
- Don't reuse namespaces across unrelated transitions
- Share namespaces only between source and destination

### Debugging

1. Enable debug visualization during development
2. Check for ID conflicts (multiple views with same ID)
3. Verify namespace is shared correctly
4. Profile animations with Instruments

## Common Pitfalls

### ID Conflicts

❌ **Problem:** Multiple views with same ID in same namespace
```swift
ForEach(items) { item in
    CardView()
        .matchedTransition(id: .card, in: namespace)  // ❌ Same ID for all
}
```

✅ **Solution:** Use unique IDs
```swift
ForEach(items) { item in
    CardView()
        .matchedTransition(id: .item(item.id), in: namespace)
}
```

### Missing withAnimation

❌ **Problem:** Transition doesn't animate
```swift
isExpanded.toggle()  // ❌ No animation
```

✅ **Solution:** Wrap state change
```swift
withAnimation(.spring()) {
    isExpanded.toggle()
}
```

### Namespace Not Shared

❌ **Problem:** Source and destination have different namespaces
```swift
// Source
.matchedTransition(id: .card, in: namespace1)

// Destination
.matchedTransition(id: .card, in: namespace2)  // ❌ Different namespace
```

✅ **Solution:** Use same namespace
```swift
@TransitionNamespace var namespace  // Shared

// Source
.matchedTransition(id: .card, in: namespace)

// Destination
.matchedTransition(id: .card, in: namespace)
```

### Conditional View Issues

❌ **Problem:** View identity changes between states
```swift
if isExpanded {
    ExpandedView().id(UUID())  // ❌ New identity each render
}
```

✅ **Solution:** Keep stable identity
```swift
if isExpanded {
    ExpandedView()
        .matchedTransition(id: .card, in: namespace)
}
```

## Documentation

### DocC Documentation

Located in `Sources/FluidTransitions/FluidTransitions.docc/`:

- Written in Markdown
- Includes code examples
- API reference with parameter docs
- Hosted at GitHub Pages

**Building Docs:**
```bash
swift package generate-documentation
```

### Inline Documentation

Use DocC format:
```swift
/// Creates a matched geometry transition between views.
///
/// Use this modifier to create smooth transitions between views that share
/// the same transition ID within a namespace.
///
/// - Parameters:
///   - id: The unique identifier for this transition
///   - namespace: The namespace to use for matching
///   - properties: Which properties to animate (default: .frame)
///
/// - Returns: A view with matched geometry effect applied
///
/// Example:
/// ```swift
/// CardView()
///     .matchedTransition(id: .card, in: namespace)
/// ```
public func matchedTransition(
    id: TransitionID,
    in namespace: TransitionNamespace,
    properties: MatchedGeometryProperties = .frame
) -> some View {
    // Implementation
}
```

## CI/CD

### GitHub Actions

Workflow for automated testing:

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Run tests
        run: swift test --enable-code-coverage
      - name: Upload coverage
        run: bash <(curl -s https://codecov.io/bash)
```

### Slack Integration

- Tests run on push and PR
- Notifications sent to Slack via webhook
- Build status and coverage reports

## File References

Key files to reference:
- Public API: `Sources/FluidTransitions/FluidTransitions.swift`
- TransitionID: `Sources/FluidTransitions/Core/TransitionID.swift`
- Main modifier: `Sources/FluidTransitions/MatchedTransitions/MatchedTransitionModifier.swift`
- Package manifest: `Package.swift`
- Dev script: `dev.sh`
- Example app: `DemoApp/ContentView.swift`
