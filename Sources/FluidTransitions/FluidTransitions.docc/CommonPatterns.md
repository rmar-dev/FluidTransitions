# Common Patterns

Discover common transition patterns and best practices.

## List-to-Detail Transitions

Animate from a list item to a full-screen detail view:

```swift
struct ProductListView: View {
    @TransitionNamespace var namespace
    @State private var selectedProduct: Product?
    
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

## Multi-Element Transitions

Coordinate multiple elements in a single transition:

```swift
struct ProfileView: View {
    @TransitionNamespace var namespace
    @State private var isExpanded = false
    
    var body: some View {
        VStack {
            // Avatar
            Circle()
                .matchedGeometryEffect(id: .avatar, in: namespace)
            
            // Name
            Text("John Doe")
                .matchedGeometryEffect(id: .title, in: namespace)
            
            // Bio
            Text("iOS Developer")
                .matchedGeometryEffect(id: .subtitle, in: namespace)
        }
    }
}
```

## Hero Image Transitions

Create App Store-style image transitions:

```swift
struct ImageGalleryView: View {
    @TransitionNamespace var namespace
    @State private var selectedImage: Image?
    
    var body: some View {
        LazyVGrid(columns: columns) {
            ForEach(images) { image in
                image.view
                    .matchedGeometryEffect(
                        id: TransitionID.item(image.id),
                        in: namespace
                    )
                    .onTapGesture {
                        selectedImage = image
                    }
            }
        }
        .fullScreenCover(item: $selectedImage) { image in
            image.view
                .matchedGeometryEffect(
                    id: TransitionID.item(image.id),
                    in: namespace
                )
        }
    }
}
```

## Interactive Gestures

Add gesture-driven transitions:

```swift
struct InteractiveCardView: View {
    @TransitionNamespace var namespace
    @State private var state = TransitionState()
    @State private var offset: CGFloat = 0
    
    var body: some View {
        CardView()
            .matchedGeometryEffect(id: .card, in: namespace)
            .offset(y: offset)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        offset = value.translation.height
                        let progress = abs(offset) / 300.0
                        state.update(progress: progress)
                    }
                    .onEnded { _ in
                        if state.progress > 0.5 {
                            state.complete()
                            // Dismiss
                        } else {
                            state.cancel()
                            withAnimation { offset = 0 }
                        }
                    }
            )
            .transitionState(state)
    }
}
```

## Tab Bar Transitions

Animate between tab content:

```swift
struct TabBarView: View {
    @TransitionNamespace var namespace
    @State private var selectedTab = 0
    
    var body: some View {
        VStack {
            TabView(selection: $selectedTab) {
                HomeView()
                    .tag(0)
                ProfileView()
                    .tag(1)
            }
            
            // Custom tab bar with indicator
            HStack {
                TabButton(title: "Home", tag: 0, selection: $selectedTab)
                TabButton(title: "Profile", tag: 1, selection: $selectedTab)
            }
            .overlay(alignment: .bottom) {
                // Animated indicator
                Capsule()
                    .fill(.blue)
                    .frame(height: 3)
                    .matchedGeometryEffect(
                        id: TransitionID.badge,
                        in: namespace
                    )
            }
        }
    }
}
```

## Best Practices

### Use Type-Safe IDs

Always extend ``TransitionID`` with semantic names:

```swift
extension TransitionID {
    static let heroCard = TransitionID("hero-card")
    static let profileAvatar = TransitionID("profile-avatar")
}
```

### Scope Your Namespaces

Use separate namespaces for independent transitions:

```swift
@TransitionNamespace var headerNamespace
@TransitionNamespace var contentNamespace
```

### Handle Edge Cases

Provide fallbacks when namespaces might be nil:

```swift
if let namespace {
    CardView()
        .matchedGeometryEffect(id: .card, in: namespace)
} else {
    CardView() // Fallback without transition
}
```

### Coordinate Timing

Use consistent animation curves for smooth transitions:

```swift
.animation(.spring(response: 0.5, dampingFraction: 0.8), value: isExpanded)
```

## See Also

- ``TransitionConfiguration``
- ``TransitionProperties``
- ``AnimationStyle``

