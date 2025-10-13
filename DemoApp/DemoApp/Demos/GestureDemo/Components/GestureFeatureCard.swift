import SwiftUI

/// Card displaying a feature with icon, title, description, and enabled state
struct GestureFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let isEnabled: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32, weight: .medium))
                .foregroundStyle(isEnabled ? color : .gray)
                .frame(height: 40)
            
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            if !isEnabled {
                Text("Root only")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.yellow.opacity(0.2))
                    .foregroundStyle(.yellow)
                    .cornerRadius(4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
                .opacity(isEnabled ? 1.0 : 0.5)
        )
    }
}

/// Row displaying gesture status
struct GestureStatusRow: View {
    let edge: String
    let status: String
    let isActive: Bool
    
    var body: some View {
        HStack {
            Text(edge)
                .font(.subheadline)
            Spacer()
            Text(status)
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(isActive ? Color.green.opacity(0.2) : Color.red.opacity(0.2))
                .foregroundStyle(isActive ? .green : .red)
                .cornerRadius(6)
        }
    }
}

