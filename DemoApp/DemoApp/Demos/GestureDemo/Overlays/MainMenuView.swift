import SwiftUI

/// Main menu overlay from left
struct MainMenuView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Text("Main Menu")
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
                    MenuItemView(icon: "house.fill", title: "Home", color: .blue)
                    MenuItemView(icon: "star.fill", title: "Favorites", color: .yellow)
                    MenuItemView(icon: "clock.fill", title: "Recent", color: .purple)
                    MenuItemView(icon: "folder.fill", title: "Browse", color: .orange)
                    MenuItemView(icon: "heart.fill", title: "Liked", color: .red)
                }
                
                Spacer()
            }
            .padding()
            .frame(width: 280)
            .background(Color(.systemBackground))
            .shadow(color: .black.opacity(0.2), radius: 10, x: 5, y: 0)
            
            Spacer()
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

/// Menu item row
struct MenuItemView: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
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

