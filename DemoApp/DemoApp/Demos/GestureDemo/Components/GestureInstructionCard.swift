import SwiftUI

/// Card displaying gesture instructions for the smart gestures demo
struct GestureInstructionCard: View {
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "hand.tap.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
                
                Text("Try These Gestures")
                    .font(.title2.bold())
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 8) {
                InstructionRow(
                    icon: "arrow.left.circle.fill",
                    text: "Swipe from left edge for menu (root only)",
                    color: .blue
                )
                InstructionRow(
                    icon: "arrow.right.circle.fill",
                    text: "Swipe from right edge for settings",
                    color: .purple
                )
                InstructionRow(
                    icon: "arrow.down.circle.fill",
                    text: "Swipe from top edge for search",
                    color: .green
                )
                InstructionRow(
                    icon: "arrow.up.circle.fill",
                    text: "Swipe from bottom edge for quick actions",
                    color: .orange
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
        .padding(.horizontal)
    }
}

/// Row displaying a single instruction with icon
struct InstructionRow: View {
    let icon: String
    let text: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

