import SwiftUI
import FluidTransitions

// MARK: - Basic Card Expansion Example
//
// This example demonstrates a simple card expansion transition using FluidTransitions.
// Tap the card to expand it, tap again to collapse.

struct BasicExample: View {
    @TransitionNamespace var namespace
    @State private var state = TransitionState()
    @State private var isExpanded = false
    
    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()
            
            if !isExpanded {
                compactCard
                    .onTapGesture {
                        state.start()
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isExpanded = true
                        }
                        
                        // Complete after animation
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            state.complete()
                        }
                    }
            } else {
                expandedCard
                    .onTapGesture {
                        state.start(direction: .backward)
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            state.complete()
                        }
                    }
            }
            
            // Progress indicator (for debugging)
            if state.isAnimating {
                progressIndicator
            }
        }
        .transitionState(state)
    }
    
    // MARK: - Compact Card
    
    private var compactCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Image
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 150)
                .matchedGeometryEffect(id: .image, in: namespace)
            
            VStack(alignment: .leading, spacing: 4) {
                // Title
                Text("Beautiful Card")
                    .font(.headline)
                    .matchedGeometryEffect(id: .title, in: namespace)
                
                // Subtitle
                Text("Tap to expand")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .matchedGeometryEffect(id: .subtitle, in: namespace)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.background)
                .matchedGeometryEffect(id: .card, in: namespace)
                .shadow(color: .black.opacity(0.1), radius: 10, y: 5)
        )
        .padding(40)
    }
    
    // MARK: - Expanded Card
    
    private var expandedCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hero Image
            RoundedRectangle(cornerRadius: 0)
                .fill(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 300)
                .matchedGeometryEffect(id: .image, in: namespace)
            
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    // Title
                    Text("Beautiful Card")
                        .font(.largeTitle)
                        .bold()
                        .matchedGeometryEffect(id: .title, in: namespace)
                    
                    // Subtitle
                    Text("Tap to collapse")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .matchedGeometryEffect(id: .subtitle, in: namespace)
                }
                
                Divider()
                
                // Additional content (only visible when expanded)
                Text("This is additional content that appears when the card is expanded. FluidTransitions makes it easy to create smooth, interactive animations.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                // Action buttons
                HStack {
                    Button("Action 1") {}
                        .buttonStyle(.bordered)
                    
                    Button("Action 2") {}
                        .buttonStyle(.borderedProminent)
                    
                    Spacer()
                }
            }
            .padding(24)
        }
        .background(
            Rectangle()
                .fill(.background)
                .matchedGeometryEffect(id: .card, in: namespace)
        )
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - Progress Indicator
    
    private var progressIndicator: some View {
        VStack {
            Spacer()
            
            HStack {
                ProgressView(value: state.progress)
                    .progressViewStyle(.linear)
                    .tint(.blue)
                
                Text("\(Int(state.progress * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding()
        }
    }
}

// MARK: - Preview

#Preview {
    BasicExample()
}

// MARK: - README
/*
 # Basic Example
 
 This example demonstrates the core features of FluidTransitions:
 
 ## Features Demonstrated
 
 1. **TransitionID Usage**
    - .card for the container
    - .image for the hero image
    - .title for the heading
    - .subtitle for secondary text
 
 2. **TransitionNamespace**
    - @TransitionNamespace property wrapper
    - Shared namespace across views
 
 3. **TransitionState**
    - Progress tracking
    - Direction control (forward/backward)
    - Lifecycle management
 
 4. **Matched Geometry Effect**
    - Multiple elements transitioning together
    - Smooth interpolation between states
 
 ## How to Run
 
 1. Add this file to an Xcode project with FluidTransitions
 2. Set BasicExample as the root view
 3. Run on simulator or device
 4. Tap the card to see the transition
 
 ## Key Concepts
 
 - Uses `matchedGeometryEffect` with type-safe IDs
 - Tracks transition progress with TransitionState
 - Smooth spring animations
 - Multiple coordinated element transitions
 
 ## Customization Ideas
 
 - Change animation curves
 - Add more transitioning elements
 - Customize timing with TransitionConfiguration
 - Add interactive gestures
 */

