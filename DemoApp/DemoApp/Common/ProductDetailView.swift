import SwiftUI
import FluidTransitions

/// Detail view for displaying a single product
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
                            Text(product.name)
                                .font(.largeTitle)
                                .bold()
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("title", product.id.uuidString),
                                    in: namespace
                                )
                            
                            Text(product.category)
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .matchedGeometryEffect(
                                    id: TransitionID.prefixed("subtitle", product.id.uuidString),
                                    in: namespace
                                )
                            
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
                        
                        if showContent {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Description")
                                    .font(.headline)
                                
                                Text(product.description)
                                    .font(.body)
                                    .foregroundStyle(.secondary)
                                
                                Text("Features")
                                    .font(.headline)
                                    .padding(.top)
                                
                                VStack(alignment: .leading, spacing: 12) {
                                    FeatureRow(icon: "checkmark.circle.fill", text: "Lifetime access")
                                    FeatureRow(icon: "arrow.down.circle.fill", text: "Instant download")
                                    FeatureRow(icon: "arrow.triangle.2.circlepath.circle.fill", text: "Free updates")
                                }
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
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showContent = true
                }
            }
        }
    }
}

/// Row displaying a feature with icon and text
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

