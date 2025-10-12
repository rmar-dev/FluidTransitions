import SwiftUI
import FluidTransitions

// MARK: - List-to-Detail Example
//
// This example demonstrates a common pattern: transitioning from a list item
// to a full-screen detail view, similar to the App Store or Photos app.

public struct ListToDetailExample: View {
    @TransitionNamespace var namespace
    @State private var selectedProduct: Product?
    
    var body: some View {
        NavigationStack {
            productList
                .navigationTitle("Products")
        }
        .fullScreenCover(item: $selectedProduct) { product in
            ProductDetailView(
                product: product,
                namespace: namespace,
                onDismiss: { selectedProduct = nil }
            )
        }
    }
    
    // MARK: - Product List
    
    private var productList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(Product.samples) { product in
                    ProductCard(
                        product: product,
                        namespace: namespace
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            selectedProduct = product
                        }
                    }
                }
            }
            .padding()
        }
    }
}

// MARK: - Product Model

struct Product: Identifiable {
    let id: UUID
    let name: String
    let category: String
    let price: Double
    let description: String
    let color: Color
    let rating: Double
    
    static let samples: [Product] = [
        Product(
            id: UUID(),
            name: "Swift Essentials",
            category: "Books",
            price: 29.99,
            description: "Master the fundamentals of Swift programming with this comprehensive guide. Perfect for beginners and intermediate developers.",
            color: .blue,
            rating: 4.8
        ),
        Product(
            id: UUID(),
            name: "SwiftUI Pro",
            category: "Books",
            price: 39.99,
            description: "Advanced SwiftUI techniques and patterns for building production-ready apps. Includes real-world examples and best practices.",
            color: .purple,
            rating: 4.9
        ),
        Product(
            id: UUID(),
            name: "iOS Design Kit",
            category: "Design",
            price: 49.99,
            description: "Professional design resources and templates for iOS apps. Includes SF Symbols, color palettes, and layout guides.",
            color: .pink,
            rating: 4.7
        ),
        Product(
            id: UUID(),
            name: "Animation Toolkit",
            category: "Tools",
            price: 24.99,
            description: "Essential tools and utilities for creating stunning animations in SwiftUI. Includes presets and custom transitions.",
            color: .orange,
            rating: 4.6
        ),
        Product(
            id: UUID(),
            name: "Code Editor Theme",
            category: "Themes",
            price: 9.99,
            description: "Beautiful, carefully crafted color scheme for Xcode. Easy on the eyes for long coding sessions.",
            color: .green,
            rating: 4.5
        ),
    ]
}

// MARK: - Product Card

struct ProductCard: View {
    let product: Product
    let namespace: Namespace.ID
    
    var body: some View {
        HStack(spacing: 16) {
            // Product Image
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [product.color, product.color.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)
                .matchedGeometryEffect(
                    id: TransitionID.prefixed("image", product.id.uuidString),
                    in: namespace
                )
            
            VStack(alignment: .leading, spacing: 4) {
                // Product Name
                Text(product.name)
                    .font(.headline)
                    .matchedGeometryEffect(
                        id: TransitionID.prefixed("title", product.id.uuidString),
                        in: namespace
                    )
                
                // Category
                Text(product.category)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .matchedGeometryEffect(
                        id: TransitionID.prefixed("subtitle", product.id.uuidString),
                        in: namespace
                    )
                
                // Rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                    
                    Text(String(format: "%.1f", product.rating))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // Price
            Text("$\(String(format: "%.2f", product.price))")
                .font(.headline)
                .foregroundStyle(product.color)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .matchedGeometryEffect(
                    id: TransitionID.prefixed("card", product.id.uuidString),
                    in: namespace
                )
                .shadow(color: .black.opacity(0.1), radius: 5, y: 2)
        )
    }
}

// MARK: - Product Detail View

struct ProductDetailView: View {
    let product: Product
    let namespace: Namespace.ID
    let onDismiss: () -> Void
    
    @State private var showContent = false
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero Image
                    RoundedRectangle(cornerRadius: 0)
                        .fill(
                            LinearGradient(
                                colors: [product.color, product.color.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(height: 300)
                        .matchedGeometryEffect(
                            id: TransitionID.prefixed("image", product.id.uuidString),
                            in: namespace
                        )
                    
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            // Product Name
                            Text(product.name)
                                .font(.largeTitle)
                                .bold()
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("title", product.id.uuidString),
                                    in: namespace
                                )
                            
                            // Category
                            Text(product.category)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("subtitle", product.id.uuidString),
                                    in: namespace
                                )
                            
                            // Rating and Price
                            HStack {
                                HStack(spacing: 4) {
                                    Image(systemName: "star.fill")
                                        .foregroundStyle(.yellow)
                                    Text(String(format: "%.1f", product.rating))
                                        .bold()
                                }
                                
                                Spacer()
                                
                                Text("$\(String(format: "%.2f", product.price))")
                                    .font(.title)
                                    .bold()
                                    .foregroundStyle(product.color)
                            }
                        }
                        
                        Divider()
                        
                        // Description
                        if showContent {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Description")
                                    .font(.headline)
                                
                                Text(product.description)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                
                                // Features
                                Text("Features")
                                    .font(.headline)
                                    .padding(.top)
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    FeatureRow(icon: "checkmark.circle.fill", text: "Lifetime access")
                                    FeatureRow(icon: "arrow.down.circle.fill", text: "Instant download")
                                    FeatureRow(icon: "arrow.triangle.2.circlepath.circle.fill", text: "Free updates")
                                    FeatureRow(icon: "doc.text.fill", text: "Detailed documentation")
                                }
                                
                                // Actions
                                VStack(spacing: 12) {
                                    Button(action: {}) {
                                        Text("Add to Cart")
                                            .font(.headline)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(product.color)
                                            .foregroundStyle(.white)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    
                                    Button(action: {}) {
                                        Text("Add to Wishlist")
                                            .font(.headline)
                                            .frame(maxWidth: .infinity)
                                            .padding()
                                            .background(product.color.opacity(0.2))
                                            .foregroundStyle(product.color)
                                            .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                }
                                .padding(.top)
                            }
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        }
                        
                        Spacer(minLength: 100)
                    }
                    .padding(24)
                }
            }
            .background(
                Rectangle()
                    .fill(.background)
                    .matchedGeometryEffect(
                        id: TransitionID.prefixed("card", product.id.uuidString),
                        in: namespace
                    )
            )
            .ignoresSafeArea(edges: .top)
            
            // Close Button
            Button(action: {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    onDismiss()
                }
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 32, height: 32)
                    )
            }
            .padding()
        }
        .onAppear {
            // Delay content appearance for smooth transition
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showContent = true
                }
            }
        }
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.green)
            
            Text(text)
                .font(.body)
        }
    }
}

// MARK: - Preview

#Preview("List") {
    ListToDetailExample()
}

#Preview("Detail") {
    @Previewable @TransitionNamespace var namespace
    
    ProductDetailView(
        product: Product.samples[0],
        namespace: namespace,
        onDismiss: {}
    )
}

// MARK: - README
/*
 # List-to-Detail Example
 
 A production-ready example of transitioning from a list to a detail view.
 
 ## Features Demonstrated
 
 1. **Dynamic TransitionIDs**
    - Using `.prefixed()` for scoped IDs
    - UUID-based unique identifiers
 
 2. **Multiple Coordinated Elements**
    - Hero image transition
    - Title and subtitle
    - Background card
 
 3. **Complex Layouts**
    - ScrollView with LazyVStack
    - fullScreenCover presentation
    - Nested view hierarchies
 
 4. **Smooth Animations**
    - Spring animations
    - Delayed content appearance
    - Coordinated timing
 
 ## How to Run
 
 1. Add both files to your Xcode project
 2. Ensure FluidTransitions package is added
 3. Set ListToDetailExample as root view
 4. Run and tap any product card
 
 ## Key Techniques
 
 - **Namespace Sharing**: Pass namespace between views
 - **Unique IDs**: Generate per-item IDs with `.prefixed()`
 - **Staggered Animations**: Delay secondary content
 - **Interactive Dismissal**: Smooth back transition
 
 ## Customization
 
 - Add more product properties
 - Implement add-to-cart functionality
 - Add horizontal scrolling for related products
 - Implement search and filtering
 - Add favorites/wishlist
 
 ## Production Tips
 
 - Use real networking for product data
 - Add loading states
 - Implement error handling
 - Consider accessibility
 - Test on different screen sizes
 */

