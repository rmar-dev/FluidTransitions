# FluidTransitions

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-iOS%2016%2B-lightgrey.svg)](https://developer.apple.com/ios/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

A modern, declarative animation framework for SwiftUI.

## 🚀 Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/rmar-dev/FluidTransitions.git", from: "1.0.0")
]
```

## 📖 Quick Start

```swift
import SwiftUI
import FluidTransitions

struct ContentView: View {
    @TransitionNamespace var transition
    
    var body: some View {
        CardView()
            .matchedTransition(id: .card, in: transition)
    }
}
```

## 📋 Requirements

- iOS 16.0+ / macOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## 🛠️ Development

```bash
# Build the package
swift build

# Run tests
swift test

# Clean build artifacts
rm -rf .build
```

## 📄 License

MIT License
