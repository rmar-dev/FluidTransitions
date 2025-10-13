import SwiftUI
import FluidTransitions

/// Example demonstrating list-to-detail transitions
struct ListToDetailExample: View {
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
