import SwiftUI
import FluidTransitions

// MARK: - Smart Gestures Demo

struct SmartGesturesDemo: View {
    @State private var navigationPath = NavigationPath()
    @State private var showSidebar = false
    @State private var showSearch = false
    @State private var showQuickActions = false
    @State private var showMainMenu = false
    @State private var iconPositions: [String: GestureIconPosition] = [:]
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            GeometryReader { geometry in
            ZStack {
                // Main content
                MainGestureView(
                    navigationPath: $navigationPath,
                    showMainMenu: $showMainMenu,
                    showSearch: $showSearch,
                    showQuickActions: $showQuickActions
                )
                .overlay(alignment: .topTrailing) {
                    // Settings button in top-right corner
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            showSidebar = true
                        }
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.purple.gradient)
                            .clipShape(Circle())
                            .shadow(radius: 4)
                    }
                    .captureGestureIconPosition(
                        id: "settings",
                        iconName: "gearshape.fill",
                        backgroundColor: .purple
                    )
                    .padding()
                }
                
                // Sidebar overlay
                if showSidebar {
                    SidebarView(isPresented: $showSidebar)
                        .transition(.move(edge: .trailing))
                        .zIndex(1)
                }
                
                // Search overlay
                if showSearch {
                    SearchView(isPresented: $showSearch)
                        .transition(.move(edge: .top))
                        .zIndex(1)
                }
                
                // Quick actions
                if showQuickActions {
                    QuickActionsView(isPresented: $showQuickActions)
                        .transition(.move(edge: .bottom))
                        .zIndex(1)
                }
                
                // Main menu
                if showMainMenu {
                    MainMenuView(isPresented: $showMainMenu)
                        .transition(.move(edge: .leading))
                        .zIndex(1)
                }
            }
            .onPreferenceChange(GestureIconPositionKey.self) { positions in
                iconPositions = positions
                FTLogger.debug("Icon positions updated", context: [
                    "count": positions.count,
                    "ids": positions.keys.joined(separator: ", ")
                ])
                for (id, pos) in positions {
                    FTLogger.debug("Position detail", context: [
                        "id": id,
                        "frame.midX": pos.frame.midX,
                        "frame.midY": pos.frame.midY
                    ])
                }
            }
            .smartEdgeGestures(
                navigationPath: $navigationPath,
                actions: [
                    .leftEdge(
                        accessibilityLabel: "Open main menu",
                        customIcon: iconPositions["menu"].map { CustomGestureIcon.from(position: $0, in: geometry) }
                    ) {
                        Task { @MainActor in
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showMainMenu = true
                            }
                        }
                    },
                    .rightEdge(
                        accessibilityLabel: "Open settings",
                        customIcon: iconPositions["settings"].map { CustomGestureIcon.from(position: $0, in: geometry) }
                    ) {
                        Task { @MainActor in
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showSidebar = true
                            }
                        }
                    },
                    .topEdge(
                        accessibilityLabel: "Open search",
                        customIcon: iconPositions["search"].map { CustomGestureIcon.from(position: $0, in: geometry) }
                    ) {
                        Task { @MainActor in
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showSearch = true
                            }
                        }
                    },
                    .bottomEdge(
                        accessibilityLabel: "Quick actions",
                        customIcon: iconPositions["quickActions"].map { CustomGestureIcon.from(position: $0, in: geometry) }
                    ) {
                        Task { @MainActor in
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                showQuickActions = true
                            }
                        }
                    }
                ]
            )
            .navigationTitle("Smart Gestures")
            }
        }
    }
}

#Preview {
    SmartGesturesDemo()
}
