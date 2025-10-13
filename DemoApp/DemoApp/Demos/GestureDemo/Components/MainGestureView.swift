import SwiftUI
import FluidTransitions

/// Main view displaying gesture features and demonstrations
struct MainGestureView: View {
    @Binding var navigationPath: NavigationPath
    @Binding var showMainMenu: Bool
    @Binding var showSearch: Bool
    @Binding var showQuickActions: Bool
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    GestureInstructionCard()
                    
                    // Features grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        GestureFeatureCard(
                            icon: "arrow.left",
                            title: "Left Edge",
                            description: "Main menu",
                            color: .blue,
                            isEnabled: navigationPath.isEmpty
                        )
                        
                        GestureFeatureCard(
                            icon: "gearshape.fill",
                            title: "Right Edge",
                            description: "Settings (custom icon)",
                            color: .purple,
                            isEnabled: true
                        )
                        
                        GestureFeatureCard(
                            icon: "magnifyingglass",
                            title: "Top Edge",
                            description: "Search (custom icon)",
                            color: .green,
                            isEnabled: true
                        )
                        
                        GestureFeatureCard(
                            icon: "square.grid.2x2.fill",
                            title: "Bottom Edge",
                            description: "Quick actions",
                            color: .orange,
                            isEnabled: true
                        )
                    }
                    .padding(.horizontal)
                    
                    // Navigation demo
                    NavigationDemoSection(navigationPath: $navigationPath)
                    
                    // Scrolling demo
                    ScrollingDemoSection()
                }
                .padding(.vertical)
                .padding(.top, 60) // Space for top buttons
            }
            
            // Floating action buttons overlaid on the view
            VStack {
                HStack {
                    // Menu button (top-left)
                    if navigationPath.isEmpty {
                        Button {
                            showMainMenu = true
                        } label: {
                            Image(systemName: "line.3.horizontal")
                                .font(.title3)
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.blue.gradient)
                                .clipShape(Circle())
                                .shadow(radius: 4)
                        }
                        .captureGestureIconPosition(
                            id: "menu",
                            iconName: "line.3.horizontal",
                            backgroundColor: .blue
                        )
                    }
                    
                    Spacer()
                    
                    // Search button (top-center)
                    Button {
                        showSearch = true
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.green.gradient)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    .captureGestureIconPosition(
                        id: "search",
                        iconName: "magnifyingglass",
                        backgroundColor: .green
                    )
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                Spacer()
                
                // Quick actions button (bottom-center)
                Button {
                    showQuickActions = true
                } label: {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.orange.gradient)
                        .clipShape(Circle())
                        .shadow(radius: 4)
                }
                .captureGestureIconPosition(
                    id: "quickActions",
                    iconName: "square.grid.2x2.fill",
                    backgroundColor: .orange
                )
                .padding(.bottom, 8)
            }
        }
    }
}

