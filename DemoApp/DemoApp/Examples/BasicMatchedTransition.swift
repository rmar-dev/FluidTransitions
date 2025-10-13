import SwiftUI
import FluidTransitions

/// Comprehensive example demonstrating card expansion with full configuration.
///
/// Features:
/// - Liquid glass design
/// - Expansion modes (push/overlay)
/// - Expansion targets (custom/fullView/fullScreen)
/// - Content and container alignment controls
/// - Edge gestures with blur
/// - Configuration sheet
/// - Automatic back navigation
struct BasicMatchedTransition: View {
    @State private var isExpanded = false
    @State private var showText = true
    @State private var animationDuration: Double = 0.6
    @State private var contentAlignment = TransitionAlignment.centered
    @State private var infoPanelAlignment = TransitionAlignment(source: .bottom, destination: .bottom)
    @State private var showInfoPanel = true
    @State private var infoPanelVisibility: ContentVisibility = .always
    @State private var infoPanelSpacing: CGFloat = 16
    @State private var expansionMode: ExpansionMode = .pushContent
    @State private var expansionTarget: ExpansionTarget? = .fullView
    @State private var customWidth: CGFloat = 400
    @State private var customHeight: CGFloat = 600
    @State private var containerWidth: CGFloat = 300
    @State private var containerHeight: CGFloat = 300
    @State private var cardWidth: CGFloat = 200
    @State private var cardHeight: CGFloat = 120
    @State private var showSettings = false
    @State private var logLevel: FTLogger.Level = .info
    @State private var showDebug = true
    @State private var heroIconScale: CGFloat = 1.0
    @State private var heroTextScale: CGFloat = 1.0
    
    // Namespace for info panel matched geometry effect
    @Namespace private var namespace
    
    // Computed: Should card render at root level (overlay/fullscreen)?
    private var shouldRenderAtRoot: Bool {
        guard isExpanded else { return false }
        return expansionMode == .overlay || expansionTarget == .fullScreen
    }
    
    // Computed: Expanded card size (intermediate state before full screen)
    private var expandedCardWidth: CGFloat {
        guard let target = expansionTarget else { return 350 }
        switch target {
        case .custom(let size):
            return size.width
        case .fullScreen, .fullView, .flexible:
            return 350  // Intermediate expanded size
        }
    }
    
    private var expandedCardHeight: CGFloat {
        guard let target = expansionTarget else { return 500 }
        switch target {
        case .custom(let size):
            return size.height
        case .fullScreen, .fullView, .flexible:
            return 500  // Intermediate expanded size
        }
    }
    
    // Computed: Should container grow in push mode?
    // Only grows when: .pushContent + .custom + (custom size > container size)
    private var shouldGrowContainer: Bool {
        guard expansionMode == .pushContent, isExpanded else { return false }
        
        if case .custom = expansionTarget {
            return customWidth > containerWidth || customHeight > containerHeight
        }
        return false
    }
    
    // Container frame for push mode with custom size
    private var dynamicContainerWidth: CGFloat {
        shouldGrowContainer ? max(containerWidth, customWidth) : containerWidth
    }
    
    private var dynamicContainerHeight: CGFloat {
        shouldGrowContainer ? max(containerHeight, customHeight) : containerHeight
    }
    
    var body: some View {
        ScreenSizeProvider {
            bodyContent
        }
        .onChange(of: logLevel) {
            FTLogger.logLevel = logLevel
            FTLogger.info("Log level changed", context: ["level": logLevel.name])
        }
        .onAppear {
            FTLogger.logLevel = logLevel
            FTLogger.info("BasicMatchedTransition appeared")
        }
    }
    
    private var bodyContent: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.2, green: 0.1, blue: 0.3),
                    Color(red: 0.1, green: 0.15, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Bar - Liquid Glass
                topBar
                    .excludeFromGestureBlur(identifier: "settings-button")
                
                // Main Content
                ScrollView {
                    VStack(spacing: 32) {
                        Text("Tap the card to expand")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.7))
                            .padding(.top, 32)
                        
                        // Dummy content above - to test push behavior
                        HStack(spacing: 16) {
                            dummyCard(icon: "star.fill", color: .yellow, label: "Above 1")
                            dummyCard(icon: "heart.fill", color: .pink, label: "Above 2")
                            dummyCard(icon: "bookmark.fill", color: .orange, label: "Above 3")
                        }
                        .padding(.horizontal, 20)
                        
                        // Card area with container
                        // Card renders here and animates to full screen if needed
                        ZStack {
                            if !shouldRenderAtRoot {
                                // Normal rendering in container
                                animatedCard
                                    .contentShape(Rectangle())
                                    .expansionContainer(
                                        mode: expansionMode,
                                        isExpanded: $isExpanded,
                                        target: expansionTarget,
                                        dimBackground: false  // No dim in push mode
                                    )
                                    .onTapGesture {
                                        FTLogger.transition("Card tapped", id: TransitionID.card, isExpanded: !isExpanded)
                                        withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                                            isExpanded.toggle()
                                        }
                                    }
                            } else {
                                // Placeholder when card renders at root
                                Color.clear
                                    .frame(width: cardWidth, height: cardHeight)
                            }
                        }
                        .frame(width: dynamicContainerWidth, height: dynamicContainerHeight)
                        .if(showDebug) { view in
                            view.debugContainerBounds(color: .red, label: "Container")
                        }
                        .padding(.horizontal, 20)
                        
                        // Dummy content below - to test push behavior
                        HStack(spacing: 16) {
                            dummyCard(icon: "flame.fill", color: .red, label: "Below 1")
                            dummyCard(icon: "leaf.fill", color: .green, label: "Below 2")
                            dummyCard(icon: "drop.fill", color: .blue, label: "Below 3")
                        }
                        .padding(.horizontal, 20)
                        
                        // More dummy content to make scrolling more visible
                        VStack(spacing: 16) {
                            ForEach(0..<3) { index in
                                dummyListItem(number: index + 1)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 32)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            // Root-level card rendering for overlay/fullscreen
            // Renders at the root ZStack to overlay EVERYTHING
            if shouldRenderAtRoot {
                animatedCard
                    .contentShape(Rectangle())
                    .expansionContainer(
                        mode: .overlay,  // Always use overlay mode at root
                        isExpanded: $isExpanded,
                        target: expansionTarget,
                        dimBackground: true,
                        showCloseButton: true
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        // Tap to collapse
                        FTLogger.transition("Root card tapped", id: TransitionID.card, isExpanded: false)
                        withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                            isExpanded = false
                        }
                    }
            }
        }
        .automaticBackNavigation()
        .interactiveEdgeGestures(actions: [
            .settingsFromRight {
                Task { @MainActor in
                    FTLogger.info("Settings gesture activated")
                    showSettings = true
                }
            },
            isExpanded ? .nativeBackNavigation {
                Task { @MainActor in
                    FTLogger.info("Back navigation gesture activated")
                    withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                        isExpanded = false
                    }
                }
            } : nil,
            isExpanded ? .dismissFromTop {
                Task { @MainActor in
                    FTLogger.info("Dismiss gesture activated")
                    withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                        isExpanded = false
                    }
                }
            } : nil
        ].compactMap { $0 })
        .sheet(isPresented: $showSettings) {
            ConfigurationSheet(
                showText: $showText,
                showInfoPanel: $showInfoPanel,
                showDebug: $showDebug,
                expansionMode: $expansionMode,
                expansionTarget: $expansionTarget,
                customWidth: $customWidth,
                customHeight: $customHeight,
                containerWidth: $containerWidth,
                containerHeight: $containerHeight,
                cardWidth: $cardWidth,
                cardHeight: $cardHeight,
                infoPanelVisibility: $infoPanelVisibility,
                infoPanelSpacing: $infoPanelSpacing,
                infoPanelAlignment: $infoPanelAlignment,
                heroIconScale: $heroIconScale,
                heroTextScale: $heroTextScale,
                contentAlignment: $contentAlignment,
                animationDuration: $animationDuration,
                logLevel: $logLevel
            )
        }
    }
    
    // MARK: - Top Bar
    
    private var topBar: some View {
        HStack {
            // Back button (when expanded)
            if isExpanded {
                Button {
                    withAnimation(.spring(duration: animationDuration, bounce: 0.3)) {
                        isExpanded = false
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                        Text("Back")
                            .font(.body)
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(.white.opacity(0.1))
                            .overlay(
                                Capsule()
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                    )
                }
                .accessibilityIdentifier("back-button")
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
            
            if !isExpanded {
                Text("FluidTransitions")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
            
            Spacer()
            
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(.white.opacity(0.1))
                            .overlay(
                                Circle()
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .accessibilityIdentifier("settings-button")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            .ultraThinMaterial,
            in: RoundedRectangle(cornerRadius: 0)
        )
        .overlay(
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.3), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 1),
            alignment: .bottom
        )
    }
    
    // MARK: - Animated Card
    
    private var animatedCard: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.4, green: 0.6, blue: 1.0),
                    Color(red: 0.6, green: 0.4, blue: 1.0),
                    Color(red: 0.5, green: 0.5, blue: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Liquid glass overlay
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.6)
            
            // Subtle highlight
            LinearGradient(
                colors: [.white.opacity(0.3), .clear, .clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .cornerRadius(isExpanded && expansionTarget == .fullScreen ? 0 : (isExpanded ? 32 : 20))
        .overlay(
            RoundedRectangle(cornerRadius: isExpanded && expansionTarget == .fullScreen ? 0 : (isExpanded ? 32 : 20))
                .stroke(.white.opacity(isExpanded && expansionTarget == .fullScreen ? 0 : 0.3), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(isExpanded && expansionTarget == .fullScreen ? 0 : 0.3),
            radius: isExpanded ? (expansionTarget == .fullScreen ? 0 : 30) : 15,
            x: 0,
            y: isExpanded ? (expansionTarget == .fullScreen ? 0 : 20) : 10
        )
        .frame(
            width: isExpanded ? expandedCardWidth : cardWidth,
            height: isExpanded ? expandedCardHeight : cardHeight
        )
        .overlay(alignment: contentAlignment.alignment(for: isExpanded)) {
            VStack(spacing: isExpanded ? 40 : 8) {
                Image(systemName: "square.fill")
                    .font(.system(size: 40))
                    .scaleEffect(isExpanded ? (2.0 * heroIconScale) : 1.0)
                    .foregroundStyle(.white)
                
                if showText {
                    Text("Card")
                        .font(.caption)
                        .scaleEffect(isExpanded ? (3.0 * heroTextScale) : 1.0)
                        .foregroundStyle(.white.opacity(isExpanded ? 1.0 : 0.8))
                        .fixedSize()
                }
            }
            .padding(isExpanded ? 40 : 16)
        }
        // Optional info panel view
        .overlay(alignment: infoPanelAlignment.alignment(for: isExpanded)) {
            if showInfoPanel && shouldShowInfoPanel {
                infoPanelView
                    .padding(infoPanelPadding)
            }
        }
        // Debug visualization
        .if(showDebug) { view in
            view.debugTransitions(label: "Card", labelPosition: .topTrailing, color: .green)
        }
    }
    
    // Info panel visibility logic
    private var shouldShowInfoPanel: Bool {
        infoPanelVisibility.shouldShow(isExpanded: isExpanded)
    }
    
    // Calculate padding based on info panel alignment using API helper
    private var infoPanelPadding: EdgeInsets {
        let currentAlignment = infoPanelAlignment.alignment(for: isExpanded)
        return currentAlignment.padding(spacing: infoPanelSpacing)
    }
    
    // Optional info panel view - switches between compact and expanded views
    // Expanded view appears at 90% of animation with fade from expanded position
    @ViewBuilder
    private var infoPanelView: some View {
        if isExpanded {
            // Expanded view - appears at 90% of animation with fade
            infoPanelExpandedView
                .transition(.opacity)
                .animation(
                    .easeOut(duration: animationDuration * 0.2)  // Quick fade in
                        .delay(animationDuration * 0.9),  // Start at 90% of expansion
                    value: isExpanded
                )
                .if(showDebug) { view in
                    view.debugTransitions(label: "InfoPanel-Expanded", labelPosition: .topTrailing, color: .orange)
                }
        } else {
            // Compact view - always visible in collapsed state
            infoPanelCompactView
                .matchedGeometryEffect(
                    id: "infoPanel",
                    in: namespace,
                    properties: .frame
                )
                .transition(.opacity)
                .animation(.easeInOut(duration: animationDuration * 0.3), value: isExpanded)
                .if(showDebug) { view in
                    view.debugTransitions(label: "InfoPanel-Compact", labelPosition: .topTrailing, color: .blue)
                }
        }
    }
    
    // Compact info panel view - minimal footer with icons
    private var infoPanelCompactView: some View {
        HStack(spacing: 16) {
            Image(systemName: "star.fill")
                .font(.caption)
                .foregroundStyle(.yellow)
            
            Image(systemName: "heart.fill")
                .font(.caption)
                .foregroundStyle(.red)
            
            Image(systemName: "bookmark.fill")
                .font(.caption)
                .foregroundStyle(.blue)
            
            Spacer()
            
            Text("Tap to see details")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.6))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .frame(height: 60)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.black.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.green, lineWidth: 2)
                )
        )
        .contentShape(Rectangle())
    }
    
    // Expanded info panel view - comprehensive details with actions
    // Appears in final position at 90% of card animation
    private var infoPanelExpandedView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header with icons
            HStack(spacing: 16) {
                Image(systemName: "star.fill")
                    .font(.title)
                    .foregroundStyle(.yellow)
                
                Image(systemName: "heart.fill")
                    .font(.title)
                    .foregroundStyle(.red)
                
                Image(systemName: "bookmark.fill")
                    .font(.title)
                    .foregroundStyle(.blue)
                
                Spacer()
                
                Image(systemName: "info.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.7))
            }
            
            // Description section
            VStack(alignment: .leading, spacing: 8) {
                Text("Info Panel Details")
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Text("This is a comprehensive test panel with multiple elements to test the layout system's ability to handle dynamic content sizing and positioning. The panel smoothly transitions from compact to expanded state.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(6)
            }
            
            Divider()
                .background(.white.opacity(0.3))
            
            // Action buttons
            HStack(spacing: 12) {
                Button(action: {}) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.2))
                        .cornerRadius(8)
                }
                
                Button(action: {}) {
                    Label("Save", systemImage: "arrow.down.circle")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.2))
                        .cornerRadius(8)
                }
                
                Button(action: {}) {
                    Label("More", systemImage: "ellipsis")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.white.opacity(0.2))
                        .cornerRadius(8)
                }
                
                Spacer()
            }
            .foregroundStyle(.white)
            
            Divider()
                .background(.white.opacity(0.3))
            
            // Stats row
            HStack(spacing: 32) {
                VStack(spacing: 4) {
                    Text("1.2K")
                        .font(.subheadline.bold())
                    Text("Likes")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
                
                VStack(spacing: 4) {
                    Text("342")
                        .font(.subheadline.bold())
                    Text("Shares")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
                
                VStack(spacing: 4) {
                    Text("89")
                        .font(.subheadline.bold())
                    Text("Saves")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
                
                VStack(spacing: 4) {
                    Text("24")
                        .font(.subheadline.bold())
                    Text("Comments")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.6))
                }
                
                Spacer()
            }
            .foregroundStyle(.white)
            
            // Additional info
            HStack(spacing: 8) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text("Updated 2 hours ago")
                    .font(.caption2)
                
                Spacer()
                
                Image(systemName: "eye")
                    .font(.caption2)
                Text("456 views")
                    .font(.caption2)
            }
            .foregroundStyle(.white.opacity(0.5))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.black.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.green, lineWidth: 2)
                )
        )
        .contentShape(Rectangle())
    }
    
    // MARK: - Dummy Content Views
    
    /// Creates a small dummy card to test push/overlay behavior
    private func dummyCard(icon: String, color: Color, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    /// Creates a list-style dummy item
    private func dummyListItem(number: Int) -> some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.white.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Text("\(number)")
                        .font(.headline)
                        .foregroundStyle(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Dummy Item \(number)")
                    .font(.body)
                    .foregroundStyle(.white)
                
                Text("This content tests push vs overlay behavior")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

#Preview {
    NavigationStack {
        BasicMatchedTransition()
    }
}

