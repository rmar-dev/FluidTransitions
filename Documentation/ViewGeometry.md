# View Geometry System

FluidTransitions provides a robust, type-safe geometry calculation system that makes it easy to work with view dimensions, screen sizes, safe areas, and relative positions.

## Overview

The `ViewGeometry` system solves common challenges when working with SwiftUI layouts:

- ✅ **No UIScreen.main deprecation** - Future-proof screen size calculations
- ✅ **Type-safe** - Strongly typed geometry information
- ✅ **Reusable** - Use anywhere in your view hierarchy
- ✅ **Environment-based** - Access geometry through SwiftUI's environment
- ✅ **Comprehensive** - Frame, safe area, screen size, and relative calculations

---

## Core Concepts

### ViewGeometry Structure

The `ViewGeometry` struct encapsulates all geometry information for a view:

```swift
public struct ViewGeometry {
    public let frame: CGRect
    public let safeAreaInsets: EdgeInsets
    public let screenSize: CGSize
    
    // Computed properties
    public var size: CGSize
    public var safeSize: CGSize
    public var safeFrame: CGRect
    public var center: CGPoint
    public var aspectRatio: CGFloat
    // ... and more
}
```

---

## Basic Usage

### Capturing View Geometry

Use `.captureGeometry()` to capture a view's geometry:

```swift
struct ContentView: View {
    @State private var geometry: ViewGeometry?
    
    var body: some View {
        MyView()
            .captureGeometry($geometry)
            .onChange(of: geometry) { newGeometry in
                if let geo = newGeometry {
                    print("View size: \(geo.size)")
                    print("Safe area: \(geo.safeSize)")
                    print("Screen size: \(geo.screenSize)")
                }
            }
    }
}
```

### Reading Geometry

Use `.readGeometry()` to access geometry in a builder closure:

```swift
MyView()
    .readGeometry { geometry in
        if geometry.isFullScreen {
            FullScreenContent()
        } else {
            CompactContent()
        }
    }
```

### Screen Size Provider

Wrap your app in `ScreenSizeProvider` to make screen size available everywhere:

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ScreenSizeProvider {
                ContentView()
            }
        }
    }
}
```

Now any child view can access screen size through the environment:

```swift
struct MyView: View {
    @Environment(\.screenSize) var screenSize
    
    var body: some View {
        Text("Screen: \(screenSize.width) × \(screenSize.height)")
    }
}
```

---

## Common Use Cases

### Full Screen Detection

```swift
.readGeometry { geometry in
    if geometry.isFullScreen {
        // View fills the entire screen
        FullScreenLayout()
    } else {
        // View is smaller
        NormalLayout()
    }
}
```

### Safe Area Calculations

```swift
.readGeometry { geometry in
    VStack {
        Header()
            .frame(height: geometry.safeAreaInsets.top + 50)
        
        Content()
            .frame(height: geometry.safeSize.height)
        
        Footer()
            .frame(height: geometry.safeAreaInsets.bottom + 30)
    }
}
```

### Aspect Ratio

```swift
.readGeometry { geometry in
    if geometry.aspectRatio > 1.0 {
        // Landscape
        HStack { /* ... */ }
    } else {
        // Portrait
        VStack { /* ... */ }
    }
}
```

### Scaled Sizing

```swift
.readGeometry { geometry in
    let targetSize = CGSize(width: 400, height: 300)
    let scaledSize = geometry.scaledSize(toFit: targetSize)
    
    Image("photo")
        .resizable()
        .frame(width: scaledSize.width, height: scaledSize.height)
}
```

---

## Advanced Features

### Preset Sizes

Use preset sizes for common layouts:

```swift
.readGeometry { geometry in
    // Full screen (ignoring safe area)
    let fullScreen = geometry.size(for: .fullScreen)
    
    // Full view (respecting safe area)
    let fullView = geometry.size(for: .fullView)
    
    // Half screen
    let halfScreen = geometry.size(for: .halfScreen)
    
    // Custom size
    let custom = geometry.size(for: .custom(CGSize(width: 300, height: 400)))
}
```

### Relative Geometry

Calculate geometry relative to another view:

```swift
let relative = RelativeGeometry(from: sourceGeometry, to: targetGeometry)

// Get the offset between views
let offset = relative.offset // CGSize

// Get the scale factor
let scale = relative.scale // CGSize (width, height)
let uniformScale = relative.uniformScale // CGFloat

// Get the distance between centers
let distance = relative.distance // CGFloat
```

### Environment Injection

Pass geometry through the environment:

```swift
struct ParentView: View {
    @State private var geometry: ViewGeometry?
    
    var body: some View {
        VStack {
            // ... content
        }
        .captureGeometry($geometry)
        .geometryEnvironment(geometry ?? defaultGeometry)
    }
}

struct ChildView: View {
    @Environment(\.viewGeometry) var geometry
    
    var body: some View {
        if let geo = geometry {
            Text("Parent size: \(geo.size.width) × \(geo.size.height)")
        }
    }
}
```

---

## Integration with FluidTransitions

### Expansion Containers

The geometry system automatically powers expansion containers:

```swift
CardView()
    .expansionContainer(
        mode: .overlay,
        isExpanded: $isExpanded,
        target: .fullScreen // Uses ViewGeometry internally
    )
```

**How it works:**
1. `ExpansionContainerModifier` creates a `ViewGeometry` from `GeometryProxy`
2. `.fullScreen` uses `viewGeometry.fullScreenSize`
3. `.fullView` uses `viewGeometry.fullViewSize`
4. No deprecated `UIScreen.main` calls!

### Custom Targets

Create custom expansion targets with geometry:

```swift
.readGeometry { geometry in
    let customSize = CGSize(
        width: geometry.screenSize.width * 0.8,
        height: geometry.screenSize.height * 0.6
    )
    
    CardView()
        .expansionContainer(
            mode: .overlay,
            isExpanded: $isExpanded,
            target: .custom(customSize)
        )
}
```

---

## API Reference

### ViewGeometry Properties

```swift
// Core properties
public let frame: CGRect
public let safeAreaInsets: EdgeInsets
public let screenSize: CGSize

// Computed properties
public var size: CGSize
public var safeSize: CGSize
public var safeFrame: CGRect
public var screenBounds: CGRect

// Centers
public var center: CGPoint
public var safeCenter: CGPoint

// Dimensions
public var aspectRatio: CGFloat
public var maxDimension: CGFloat
public var minDimension: CGFloat

// Presets
public var fullViewSize: CGSize
public var fullScreenSize: CGSize

// State
public var isFullScreen: Bool
public var respectsSafeArea: Bool
```

### View Extensions

```swift
// Capture geometry
func captureGeometry(_ geometry: Binding<ViewGeometry?>) -> some View

// Read geometry
func readGeometry<Content: View>(
    @ViewBuilder content: @escaping (ViewGeometry) -> Content
) -> some View

// Environment injection
func geometryEnvironment(_ geometry: ViewGeometry) -> some View
```

### ScreenSizeProvider

```swift
public struct ScreenSizeProvider<Content: View>: View {
    public init(@ViewBuilder content: () -> Content)
}
```

### Environment Values

```swift
@Environment(\.viewGeometry) var viewGeometry: ViewGeometry?
@Environment(\.screenSize) var screenSize: CGSize
```

### RelativeGeometry

```swift
public struct RelativeGeometry {
    public let source: ViewGeometry
    public let target: ViewGeometry
    
    public var offset: CGSize
    public var scale: CGSize
    public var uniformScale: CGFloat
    public var distance: CGFloat
    
    public init(from source: ViewGeometry, to target: ViewGeometry)
}
```

---

## Best Practices

### 1. Use ScreenSizeProvider at Root

Wrap your root view to provide screen size everywhere:

```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ScreenSizeProvider {
                RootView()
            }
        }
    }
}
```

### 2. Capture Geometry for Dynamic Layouts

Capture geometry when you need to respond to size changes:

```swift
@State private var geometry: ViewGeometry?

var body: some View {
    AdaptiveLayout(geometry: geometry)
        .captureGeometry($geometry)
}
```

### 3. Use readGeometry for Immediate Access

Use `.readGeometry()` when you only need geometry for rendering:

```swift
MyView()
    .readGeometry { geometry in
        // Use geometry immediately
    }
```

### 4. Avoid Capturing Unnecessarily

Don't capture geometry if you don't need to observe changes:

```swift
// ❌ Unnecessary state
@State private var geometry: ViewGeometry?

// ✅ Use readGeometry instead
.readGeometry { geometry in
    // Use directly
}
```

### 5. Use Environment for Deep Hierarchies

Pass geometry through environment for nested views:

```swift
// Parent
.geometryEnvironment(myGeometry)

// Child (anywhere in hierarchy)
@Environment(\.viewGeometry) var geometry
```

---

## Performance

### Efficient Geometry Capture

- Geometry capture uses `@State` and `onChange` for minimal re-renders
- Only updates when `GeometryProxy.size` changes
- No continuous polling or timers

### Memory

- `ViewGeometry` is a lightweight value type (struct)
- No retained closures or reference cycles
- Automatic cleanup when views are removed

### Optimization Tips

```swift
// ✅ Good: Capture once at root
@State private var rootGeometry: ViewGeometry?

ScrollView {
    ForEach(items) { item in
        ItemView(item: item, rootGeometry: rootGeometry)
    }
}
.captureGeometry($rootGeometry)

// ❌ Avoid: Capturing in each list item
ForEach(items) { item in
    ItemView(item: item)
        .captureGeometry($itemGeometry) // Expensive in loops!
}
```

---

## Examples

### Adaptive Layout Based on Screen Size

```swift
struct AdaptiveView: View {
    @Environment(\.screenSize) var screenSize
    
    var body: some View {
        if screenSize.width < 600 {
            CompactLayout()
        } else if screenSize.width < 900 {
            RegularLayout()
        } else {
            ExpansiveLayout()
        }
    }
}
```

### Full Screen Modal with Safe Area

```swift
struct ModalView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        Color.white
            .readGeometry { geometry in
                VStack {
                    // Header respects safe area
                    Header()
                        .padding(.top, geometry.safeAreaInsets.top)
                    
                    // Content fills safe area
                    Content()
                        .frame(height: geometry.safeSize.height)
                    
                    // Footer respects safe area
                    Footer()
                        .padding(.bottom, geometry.safeAreaInsets.bottom)
                }
            }
    }
}
```

### Scaling Image to Fit

```swift
struct ScaledImage: View {
    let image: String
    let targetSize: CGSize
    
    var body: some View {
        GeometryReader { geometry in
            let viewGeometry = ViewGeometry(from: geometry)
            let scaledSize = viewGeometry.scaledSize(toFit: targetSize)
            
            Image(image)
                .resizable()
                .frame(width: scaledSize.width, height: scaledSize.height)
                .position(x: viewGeometry.center.x, y: viewGeometry.center.y)
        }
    }
}
```

### Relative Positioning

```swift
struct RelativePositionExample: View {
    @State private var sourceGeometry: ViewGeometry?
    @State private var targetGeometry: ViewGeometry?
    
    var body: some View {
        ZStack {
            SourceView()
                .captureGeometry($sourceGeometry)
            
            TargetView()
                .captureGeometry($targetGeometry)
        }
        .onChange(of: [sourceGeometry, targetGeometry]) { _ in
            if let source = sourceGeometry, let target = targetGeometry {
                let relative = RelativeGeometry(from: source, to: target)
                print("Offset: \(relative.offset)")
                print("Scale: \(relative.scale)")
                print("Distance: \(relative.distance)")
            }
        }
    }
}
```

---

## Troubleshooting

### Geometry Not Updating

**Problem**: Captured geometry doesn't update
**Solutions**:
- Ensure view has a size (not zero)
- Check that view is visible in hierarchy
- Verify `@State` binding is correct

### Zero Screen Size

**Problem**: `screenSize` is `.zero`
**Solutions**:
- Wrap app in `ScreenSizeProvider`
- Ensure `GeometryReader` is at appropriate level
- Check platform (iOS/macOS)

### Safe Area Issues

**Problem**: Safe area insets are incorrect
**Solutions**:
- Don't use `.ignoresSafeArea()` before capturing
- Capture geometry before modifiers that affect safe area
- Use `.safeSize` for content that respects safe area

---

## See Also

- [Expansion Modes](./ExpansionModes.md)
- [Interactive Gestures](./InteractiveGestures.md)
- [Matched Transitions](./MatchedTransitions.md)




