import SwiftUI
import FluidTransitions

/// Card component for displaying a product in a list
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

