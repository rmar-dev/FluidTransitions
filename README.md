# FluidTransitions

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2016%2B%20%7C%20macOS%2013%2B-lightgrey.svg)](https://developer.apple.com/ios/)
[![Tests](https://github.com/rmar-dev/FluidTransitions/workflows/Tests/badge.svg)](https://github.com/rmar-dev/FluidTransitions/actions)
[![codecov](https://codecov.io/gh/rmar-dev/FluidTransitions/branch/main/graph/badge.svg)](https://codecov.io/gh/rmar-dev/FluidTransitions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**A modern, type-safe animation framework for SwiftUI that makes building fluid, interactive transitions effortless.**

FluidTransitions extends SwiftUI's `matchedGeometryEffect` with a declarative, composable API that handles the complexity of custom transitions while maintaining type safety and performance.

---

## ✨ Features

- 🎯 **Type-Safe IDs** - Compile-time safety with `TransitionID`
- 🔄 **Declarative API** - Simplified `.matchedTransition()` modifier
- 📦 **Zero Dependencies** - Pure SwiftUI implementation
- 🎨 **Customizable** - Full control over animation properties
- 🧪 **Well-Tested** - >90% code coverage with comprehensive test suite
- ⚡️ **Performant** - Optimized for 60fps animations
- 📱 **Interactive Gestures** - Native iOS-style swipe to dismiss and edge navigation
- 🔍 **Debug Tools** - Visual debugging with `.debugTransitions()`
- 🌐 **Environment Injection** - Share namespaces across view hierarchies
- 🎭 **Property Matching** - Control frame, position, size independently
- 📐 **Expansion Modes** - Push content or overlay with `.expansionContainer()`
- 📏 **Robust Geometry System** - Type-safe view dimensions, screen sizes, and safe areas

---

## 🚀 Installation

### Swift Package Manager

Add FluidTransitions to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/rmar-dev/FluidTransitions.git", from: "0.2.0")
]
```

Or in Xcode: **File → Add Package Dependencies** and enter the repository URL.

---

## 📖 Quick Start

### Basic Card Transition

```swift
import SwiftUI
import FluidTransitions

struct ContentView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            if !isExpanded {
                CardView()
                    .matchedTransition(id: .card, in: namespace)
                    .onTapGesture { 
                        withAnimation(.spring()) {
                            isExpanded = true
                        }
                    }
            } else {
                ExpandedCardView()
                    .matchedTransition(id: .card, in: namespace)
                    .onTapGesture {
                        withAnimation(.spring()) {
                            isExpanded = false
                        }
                    }
            }
        }
    }
}
```

### List-to-Detail Transition

```swift
struct ProductListView: View {
    @TransitionNamespace var namespace
    @State private var selectedProduct: Product?
    
    var body: some View {
        ScrollView {
            ForEach(products) { product in
                ProductCard(product: product)
                    .matchedTransition(id: .item(product.id), in: namespace)
                    .onTapGesture { selectedProduct = product }
            }
        }
        .fullScreenCover(item: $selectedProduct) { product in
            ProductDetailView(product: product)
                .matchedTransition(id: .item(product.id), in: namespace)
        }
    }
}
```

### Multiple Matched Elements

Animate multiple elements together with different IDs:

```swift
struct ProfileView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            if isExpanded {
                expandedView
            } else {
                compactView
            }
        }
    }
    
    var compactView: some View {
        HStack {
            Circle()
                .matchedTransition(id: .image, in: namespace)
            VStack {
                Text("Name")
                    .matchedTransition(id: .title, in: namespace)
                Text("Bio")
                    .matchedTransition(id: .subtitle, in: namespace)
            }
        }
    }
    
    var expandedView: some View {
        VStack {
            Circle()
                .matchedTransition(id: .image, in: namespace)
            Text("Name")
                .matchedTransition(id: .title, in: namespace)
            Text("Bio")
                .matchedTransition(id: .subtitle, in: namespace)
        }
    }
}
```

### Expansion Modes

Control whether expansions push content or overlay on top:

```swift
struct CardView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        Card()
            .matchedTransition(id: .card, in: namespace)
            .frame(height: isExpanded ? 400 : 100)
            .expansionContainer(
                mode: .overlay,        // .pushContent or .overlay
                isExpanded: $isExpanded,
                dimBackground: true,
                showCloseButton: true
            )
            .onTapGesture {
                withAnimation(.spring()) {
                    isExpanded.toggle()
                }
            }
    }
}
```

### Interactive Gestures

Add native iOS-style gestures for dismissal and navigation:

```swift
struct ModalView: View {
    @State private var isPresented = false
    
    var body: some View {
        FullScreenContent()
            // Swipe down to dismiss (like iOS Photos)
            .interactiveDismiss(
                isPresented: $isPresented,
                direction: .down
            )
            // Edge swipes for back/forward (like Safari)
            .interactiveNavigation(
                onBack: { /* handle back */ },
                onForward: { /* handle forward */ }
            )
    }
}
```

**Supported Gestures:**
- ✅ Swipe to dismiss (down, up, left, right)
- ✅ Edge swipe navigation (back/forward)
- ✅ Velocity-based recognition
- ✅ Visual feedback with scaling and indicators

### View Geometry System

Access view dimensions, screen sizes, and safe areas without deprecation warnings:

```swift
// Wrap your app to provide screen size everywhere
ScreenSizeProvider {
    ContentView()
}

// Access in any child view
struct MyView: View {
    @Environment(\.screenSize) var screenSize
    
    var body: some View {
        Text("Screen: \(screenSize.width) × \(screenSize.height)")
            .readGeometry { geometry in
                // Full access to view geometry
                if geometry.isFullScreen {
                    FullScreenLayout()
                } else {
                    CompactLayout()
                }
            }
    }
}
```

**Features:**
- ✅ No `UIScreen.main` deprecation warnings
- ✅ Type-safe geometry information
- ✅ Safe area calculations
- ✅ Relative positioning
- ✅ Environment-based access

### Environment Injection

Share namespaces across view hierarchies without explicit passing:

```swift
struct ParentView: View {
    @TransitionNamespace var namespace
    
    var body: some View {
        ChildView()
            .transitionNamespace(namespace)
    }
}

struct ChildView: View {
    var body: some View {
        Text("Hello")
            .matchedTransition(id: .greeting)  // Uses namespace from environment
    }
}
```

### Debug Visualization

Enable visual debugging during development:

```swift
CardView()
    .matchedTransition(id: .card, in: namespace)
    .debugTransitions()  // Shows bounds and IDs

// Or with custom options
CardView()
    .matchedTransition(id: .card, in: namespace)
    .debugTransition(
        id: .card,
        showBounds: true,
        color: .green
    )
```

### Property Control

Specify which properties to animate:

```swift
// Animate only position
.matchedTransition(id: .card, in: namespace, properties: .position)

// Animate position and size separately
.matchedTransition(id: .card, in: namespace, properties: [.position, .size])

// Animate frame (position + size together)
.matchedTransition(id: .card, in: namespace, properties: .frame)

// Use default properties (frame + opacity)
.matchedTransition(id: .card, in: namespace, properties: .default)
```

### Custom Identifiers

```swift
// Extend TransitionID with your own identifiers
extension TransitionID {
    static let heroImage = TransitionID("hero-image")
    static let profileAvatar = TransitionID("profile-avatar")
}

// Use built-in identifiers
.matchedTransition(id: .card, in: namespace)
.matchedTransition(id: .image, in: namespace)
.matchedTransition(id: .background, in: namespace)

// Or use factory methods for dynamic IDs
.matchedTransition(id: .item(index), in: namespace)
.matchedTransition(id: .item(uuid), in: namespace)
```

---

## 📚 Documentation

- [Getting Started Guide](Documentation/GettingStarted.md)
- [API Documentation](https://rmar-dev.github.io/FluidTransitions/documentation/fluidtransitions/)
- [Examples](Examples/)
- [Migration Guide](Documentation/MigrationGuide.md)

---

## 🎯 Core Concepts

### TransitionID

Type-safe identifiers for matched views:

```swift
let id1 = TransitionID("custom-id")
let id2: TransitionID = "string-literal"  // ExpressibleByStringLiteral
let id3 = TransitionID.card  // Common identifier
let id4 = TransitionID.item(42)  // Factory method
```

### TransitionNamespace

Property wrapper around SwiftUI's `Namespace`:

```swift
@TransitionNamespace var namespace

// Or inject via environment
SomeView()
    .transitionNamespace(namespace)
```

### TransitionState

Observable state for tracking transition progress:

```swift
@State var transitionState = TransitionState()

Text("Progress: \(transitionState.progress)")
```

---

## 🎨 Examples

Check out the [DemoApp](DemoApp/) for complete working examples:

- **BasicMatchedTransition** - Simple card expansion with spring animation
- **MultipleMatchedViews** - Multiple elements animating together
- **DebugTransitionExample** - Visual debugging demonstration
- **ListToDetailExample** - List-to-detail transitions with full screen cover
- **NavigationTransitionExample** - NavigationStack integration
- **PhotoGalleryExample** - Grid layout with photo expansions

Run the demo app:
```bash
./dev.sh demo
```

---

## 📋 Requirements

- **iOS** 16.0+ / **macOS** 13.0+
- **Swift** 5.9+
- **Xcode** 15.0+

---

## 🛠️ Development

### Building

```bash
# Build the package
swift build

# Run tests
swift test

# Run tests with coverage
swift test --enable-code-coverage

# Clean build artifacts
rm -rf .build
```

### Linting

```bash
# Install SwiftLint (if needed)
brew install swiftlint

# Run linter
swiftlint

# Auto-fix issues
swiftlint --fix
```

### Testing

```bash
# Run all tests
swift test

# Run specific test
swift test --filter TransitionIDTests

# Run with verbose output
swift test -v
```

---

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

### Quick Contribution Guide

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes with tests
4. Ensure all tests pass (`swift test`)
5. Run SwiftLint (`swiftlint`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to your branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

---

## 📄 License

FluidTransitions is available under the MIT license. See the [LICENSE](LICENSE) file for more info.

---

## 🙏 Acknowledgments

- Inspired by SwiftUI's `matchedGeometryEffect`
- Built with ❤️ for the SwiftUI community

---

## 📞 Support

- 🐛 [Report a bug](https://github.com/rmar-dev/FluidTransitions/issues/new?template=bug_report.md)
- 💡 [Request a feature](https://github.com/rmar-dev/FluidTransitions/issues/new?template=feature_request.md)
- 💬 [Discussions](https://github.com/rmar-dev/FluidTransitions/discussions)
- 📧 Email: support@fluidtransitions.dev

---

Made with ☕️ and SwiftUI
