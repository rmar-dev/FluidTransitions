import SwiftUI

/// Sidebar overlay for settings
struct SidebarView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        HStack {
            Spacer()
            
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("Settings")
                        .font(.title.bold())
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
                
                Divider()
                
                VStack(alignment: .leading, spacing: 16) {
                    SidebarItem(icon: "person.fill", title: "Account")
                    SidebarItem(icon: "bell.fill", title: "Notifications")
                    SidebarItem(icon: "paintbrush.fill", title: "Appearance")
                    SidebarItem(icon: "hand.raised.fill", title: "Privacy")
                    SidebarItem(icon: "info.circle.fill", title: "About")
                }
                
                Spacer()
            }
            .padding()
            .frame(width: 280)
            .background(Color(.systemBackground))
            .shadow(color: .black.opacity(0.2), radius: 10, x: -5, y: 0)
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

/// Item in the sidebar menu
struct SidebarItem: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.blue)
                .frame(width: 30)
            Text(title)
                .font(.body)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 8)
    }
}

