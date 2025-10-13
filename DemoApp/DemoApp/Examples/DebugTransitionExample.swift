import SwiftUI
import FluidTransitions

/// Example demonstrating debug visualization for transitions.
///
/// This example shows:
/// - `.debugTransitions()` modifier usage
/// - `.debugTransition(id:)` variant with ID display
/// - Toggle to show/hide debug overlays
/// - Visualization of bounds and transition IDs
struct DebugTransitionExample: View {
    @TransitionNamespace var transition
    @State private var isExpanded = false
    @State private var showDebug = true
    
    var body: some View {
        VStack(spacing: 20) {
            Toggle("Show Debug Overlay", isOn: $showDebug)
                .padding()
                .background(Color(.systemGroupedBackground))
                .cornerRadius(10)
                .padding(.horizontal)
            
            Text("Debug mode helps visualize:")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading, spacing: 4) {
                Label("Transition IDs", systemImage: "tag")
                Label("View bounds", systemImage: "rectangle.dashed")
                Label("View dimensions", systemImage: "ruler")
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal)
            
            Spacer()
            
            if isExpanded {
                expandedView
            } else {
                compactView
            }
            
            Spacer()
            
            Button(isExpanded ? "Collapse" : "Expand") {
                withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                    isExpanded.toggle()
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
    }
    
    private var compactView: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(.blue.gradient)
            .frame(width: 150, height: 100)
            .matchedTransition(id: .card, in: transition)
            .overlay {
                Text("Card")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .if(showDebug) { view in
                view.debugTransition(id: .card, color: .green)
            }
    }
    
    private var expandedView: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(.blue.gradient)
            .frame(maxWidth: .infinity)
            .frame(height: 300)
            .matchedTransition(id: .card, in: transition)
            .overlay {
                VStack(spacing: 12) {
                    Text("Card")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                    
                    Text("Expanded View")
                        .font(.title3)
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .if(showDebug) { view in
                view.debugTransition(id: .card, color: .green)
            }
    }
}

#Preview {
    DebugTransitionExample()
}
