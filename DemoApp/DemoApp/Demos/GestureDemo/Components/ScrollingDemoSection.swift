import SwiftUI

/// Section demonstrating scroll compatibility with smart gestures
struct ScrollingDemoSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scroll Compatibility")
                .font(.headline)
            
            Text("Try scrolling vertically - gestures use angle detection to avoid conflicts")
                .font(.caption)
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                ForEach(0..<5) { index in
                    HStack {
                        Image(systemName: "circle.fill")
                            .foregroundStyle(.blue)
                        Text("Scroll item \(index + 1)")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.tertiary)
                    }
                    .padding()
                    .background(Color(.tertiarySystemBackground))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

