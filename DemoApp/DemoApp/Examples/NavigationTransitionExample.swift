import SwiftUI
import FluidTransitions

/// Example demonstrating navigation transitions with NavigationStack.
///
/// This example shows:
/// - Using `.matchedTransition()` with NavigationStack
/// - Navigation link presentations
/// - Push/pop transitions
/// - Multiple cards in a scrollable list
struct NavigationTransitionExample: View {
    @TransitionNamespace var transition
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(0..<8) { index in
                    NavigationLink(value: index) {
                        NavCard(index: index)
                            .matchedTransition(
                                id: .item(index),
                                in: transition
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Navigation")
        .navigationDestination(for: Int.self) { index in
            DetailNavView(index: index, namespace: transition, isSource: false)
        }
    }
}

struct NavCard: View {
    let index: Int
    
    private var color: Color {
        let colors: [Color] = [.blue, .purple, .pink, .red, .orange, .green, .teal, .indigo]
        return colors[index % colors.count]
    }
    
    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(color.gradient)
            .frame(height: 120)
            .overlay {
                VStack(spacing: 8) {
                    Image(systemName: "\(index + 1).circle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                    
                    Text("Card \(index + 1)")
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
            }
            .shadow(color: color.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

struct DetailNavView: View {
    let index: Int
    let namespace: Namespace.ID
    let isSource: Bool
    
    private var color: Color {
        let colors: [Color] = [.blue, .purple, .pink, .red, .orange, .green, .teal, .indigo]
        return colors[index % colors.count]
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                RoundedRectangle(cornerRadius: 24)
                    .fill(color.gradient)
                    .frame(height: 300)
                    .matchedTransition(
                        id: .item(index),
                        in: namespace,
                        isSource: isSource
                    )
                    .overlay {
                        VStack(spacing: 12) {
                            Image(systemName: "\(index + 1).circle.fill")
                                .font(.system(size: 80))
                                .foregroundStyle(.white)
                            
                            Text("Detail \(index + 1)")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                        }
                    }
                    .shadow(color: color.opacity(0.3), radius: 15, x: 0, y: 10)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("About This Card")
                        .font(.title2.bold())
                    
                    Text("This is the detail view for card \(index + 1). The transition uses FluidTransitions' matched geometry effect to create a smooth animation from the list to this detail view.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                    
                    Divider()
                    
                    VStack(alignment: .leading, spacing: 12) {
                        DetailRow(icon: "tag.fill", title: "ID", value: "\(index)")
                        DetailRow(icon: "paintpalette.fill", title: "Color", value: color.description)
                        DetailRow(icon: "wand.and.stars", title: "Transition", value: "Matched Geometry")
                    }
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(16)
                
                Spacer(minLength: 40)
            }
            .padding()
        }
        .navigationTitle("Card \(index + 1)")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline.bold())
        }
    }
}

#Preview {
    NavigationStack {
        NavigationTransitionExample()
    }
}

