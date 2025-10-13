import SwiftUI
import FluidTransitions

/// Example demonstrating multiple matched views animating together.
///
/// This example shows:
/// - Multiple `.matchedTransition()` calls with different IDs
/// - Coordinated animations across multiple elements
/// - Complex layout transitions
struct MultipleMatchedViews: View {
    @TransitionNamespace var transition
    @State private var isExpanded = false
    @State private var animationDuration: Double = 0.6
    
    var body: some View {
        VStack(spacing: 20) {
            // Animation duration slider
            VStack(spacing: 8) {
                HStack {
                    Text("Animation Duration")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(String(format: "%.1fs", animationDuration))
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.blue)
                }
                
                Slider(value: $animationDuration, in: 0.2...2.0, step: 0.1)
                    .tint(.blue)
            }
            .padding(.horizontal)
            .padding(.top)
            
            Text("Tap the card to expand")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            animatedCard
            
            Spacer()
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                isExpanded.toggle()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    
    private var animatedCard: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: isExpanded ? 24 : 12)
                .fill(.ultraThinMaterial)
                .matchedTransition(id: .background, in: transition)
            
            // Content layout
            if isExpanded {
                expandedContent
            } else {
                compactContent
            }
        }
        .frame(
            width: isExpanded ? 350 : nil,
            height: isExpanded ? 500 : 80
        )
        .padding(.horizontal, isExpanded ? 0 : 16)
    }
    
    private var compactContent: some View {
        HStack(spacing: 12) {
            // Avatar with icon
            ZStack {
                Circle()
                    .fill(.blue.gradient)
                
                Image(systemName: "star.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.white)
            }
            .frame(width: 50, height: 50)
            .matchedTransition(id: .image, in: transition)
            
            // Title and subtitle
            VStack(alignment: .leading, spacing: 4) {
                Text("Title")
                    .font(.system(size: 17, weight: .semibold))
                    .fixedSize()
                    .matchedTransition(id: .title, in: transition)
                
                Text("Subtitle")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize()
                    .matchedTransition(id: .subtitle, in: transition)
            }
            
            Spacer()
            
            // Chevron icon
            Image(systemName: "chevron.right")
                .font(.system(size: 14))
                .foregroundStyle(.tertiary)
                .matchedTransition(id: .icon, in: transition)
        }
        .padding()
    }
    
    private var expandedContent: some View {
        VStack(spacing: 20) {
            // Close button
            HStack {
                Spacer()
                
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(.secondary)
                    .matchedTransition(id: .icon, in: transition)
            }
            .padding(.horizontal)
            
            Spacer()
            
            // Large avatar with icon
            ZStack {
                Circle()
                    .fill(.blue.gradient)
                
                Image(systemName: "star.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(.white)
            }
            .frame(width: 120, height: 120)
            .matchedTransition(id: .image, in: transition)
            
            // Large title
            Text("Title")
                .font(.system(size: 34, weight: .bold))
                .fixedSize()
                .matchedTransition(id: .title, in: transition)
            
            // Large subtitle
            Text("Subtitle")
                .font(.system(size: 20))
                .foregroundStyle(.secondary)
                .fixedSize()
                .matchedTransition(id: .subtitle, in: transition)
            
            Spacer()
            
            Text("Tap anywhere to collapse")
                .font(.caption)
                .foregroundStyle(.tertiary)
                .padding()
        }
        .padding()
    }
}

#Preview {
    MultipleMatchedViews()
}

