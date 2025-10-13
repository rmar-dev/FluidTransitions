import SwiftUI

/// Quick actions overlay from bottom
struct QuickActionsView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: 20) {
                HStack {
                    Text("Quick Actions")
                        .font(.title2.bold())
                    Spacer()
                    Button {
                        withAnimation {
                            isPresented = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                    QuickActionButton(icon: "camera.fill", title: "Camera", color: .blue)
                    QuickActionButton(icon: "photo.fill", title: "Photos", color: .purple)
                    QuickActionButton(icon: "doc.fill", title: "Files", color: .orange)
                    QuickActionButton(icon: "note.text", title: "Note", color: .green)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(20, corners: [.topLeft, .topRight])
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: -5)
        }
        .background(
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation {
                        isPresented = false
                    }
                }
        )
    }
}

/// Button for a quick action
struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(color.gradient)
                .cornerRadius(16)
            
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

