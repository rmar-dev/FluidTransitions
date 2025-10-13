import SwiftUI

// MARK: - Expandable Card

/// A high-level component for creating expandable cards with hero content and optional info panels.
///
/// This component provides a complete solution for card-based matched transitions, allowing you to:
/// - Define custom hero content that scales/transforms on expansion
/// - Add optional info panels that appear/disappear with configurable positioning
/// - Control expansion behavior with different modes and targets
///
/// Example:
/// ```swift
/// struct MyView: View {
///     @State private var isExpanded = false
///     @TransitionNamespace var namespace
///
///     var body: some View {
///         ExpandableCard(
///             id: .myCard,
///             namespace: namespace,
///             isExpanded: $isExpanded,
///             expansionMode: .overlay,
///             expansionTarget: .fullScreen
///         ) {
///             // Hero content
///             VStack {
///                 Image(systemName: "star.fill")
///                 Text("Title")
///             }
///         } infoPanel: {
///             // Optional info panel
///             HStack {
///                 Button("Action 1") { }
///                 Button("Action 2") { }
///             }
///         }
///     }
/// }
/// ```
public struct ExpandableCard<HeroContent: View, InfoPanel: View>: View {
    // MARK: - Properties
    
    let id: TransitionID
    let namespace: Namespace.ID
    @Binding var isExpanded: Bool
    
    // Expansion configuration
    let expansionMode: ExpansionMode
    let expansionTarget: ExpansionTarget?
    let dimBackground: Bool
    let backgroundOpacity: Double
    let showCloseButton: Bool
    
    // Content alignment
    let heroContentAlignment: TransitionAlignment
    let infoPanelAlignment: TransitionAlignment
    let infoPanelVisibility: ContentVisibility
    let infoPanelSpacing: CGFloat
    let infoPanelLayout: InfoPanelLayout?
    
    // Content scaling
    let heroIconScale: CGFloat
    let heroTextScale: CGFloat
    
    // Content builders
    let heroContent: (Bool) -> HeroContent  // Receives isExpanded
    let infoPanel: (() -> InfoPanel)?
    
    // Background styling
    let backgroundGradient: [Color]
    let cornerRadius: (collapsed: CGFloat, expanded: CGFloat)
    let shadowRadius: (collapsed: CGFloat, expanded: CGFloat)
    
    // MARK: - Initialization
    
    /// Creates an expandable card with hero content and optional info panel.
    ///
    /// - Parameters:
    ///   - id: Unique identifier for the matched transition
    ///   - namespace: Namespace for coordinating the transition
    ///   - isExpanded: Binding to expansion state
    ///   - expansionMode: How the card expands (.pushContent or .overlay)
    ///   - expansionTarget: Target size for expansion (default: .fullView)
    ///   - dimBackground: Whether to dim background in overlay mode (default: true)
    ///   - backgroundOpacity: Opacity of dimmed background (default: 0.5)
    ///   - showCloseButton: Show close button in overlay mode (default: true)
    ///   - heroContentAlignment: Alignment of hero content (default: .centered)
    ///   - infoPanelAlignment: Alignment of info panel (default: bottom)
    ///   - infoPanelVisibility: When to show info panel (default: .destinationOnly)
    ///   - infoPanelSpacing: Spacing around info panel (default: 16)
    ///   - infoPanelLayout: Smart layout configuration for info panel (optional)
    ///   - heroIconScale: Scale multiplier for icons when expanded (default: 1.0)
    ///   - heroTextScale: Scale multiplier for text when expanded (default: 1.0)
    ///   - backgroundGradient: Colors for card background (default: blue gradient)
    ///   - cornerRadius: Corner radii for collapsed and expanded states (default: 20, 32)
    ///   - shadowRadius: Shadow radii for collapsed and expanded states (default: 15, 30)
    ///   - heroContent: Builder for hero content (receives isExpanded)
    ///   - infoPanel: Optional builder for info panel
    public init(
        id: TransitionID,
        namespace: Namespace.ID,
        isExpanded: Binding<Bool>,
        expansionMode: ExpansionMode = .overlay,
        expansionTarget: ExpansionTarget? = .fullView,
        dimBackground: Bool = true,
        backgroundOpacity: Double = 0.5,
        showCloseButton: Bool = true,
        heroContentAlignment: TransitionAlignment = .centered,
        infoPanelAlignment: TransitionAlignment = TransitionAlignment(source: .bottom, destination: .bottom),
        infoPanelVisibility: ContentVisibility = .destinationOnly,
        infoPanelSpacing: CGFloat = 16,
        infoPanelLayout: InfoPanelLayout? = nil,
        heroIconScale: CGFloat = 1.0,
        heroTextScale: CGFloat = 1.0,
        backgroundGradient: [Color] = [
            Color(red: 0.4, green: 0.6, blue: 1.0),
            Color(red: 0.6, green: 0.4, blue: 1.0),
            Color(red: 0.5, green: 0.5, blue: 1.0)
        ],
        cornerRadius: (collapsed: CGFloat, expanded: CGFloat) = (20, 32),
        shadowRadius: (collapsed: CGFloat, expanded: CGFloat) = (15, 30),
        @ViewBuilder heroContent: @escaping (Bool) -> HeroContent,
        @ViewBuilder infoPanel: @escaping () -> InfoPanel
    ) {
        self.id = id
        self.namespace = namespace
        self._isExpanded = isExpanded
        self.expansionMode = expansionMode
        self.expansionTarget = expansionTarget
        self.dimBackground = dimBackground
        self.backgroundOpacity = backgroundOpacity
        self.showCloseButton = showCloseButton
        self.heroContentAlignment = heroContentAlignment
        self.infoPanelAlignment = infoPanelAlignment
        self.infoPanelVisibility = infoPanelVisibility
        self.infoPanelSpacing = infoPanelSpacing
        self.infoPanelLayout = infoPanelLayout
        self.heroIconScale = heroIconScale
        self.heroTextScale = heroTextScale
        self.backgroundGradient = backgroundGradient
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.heroContent = heroContent
        self.infoPanel = infoPanel
    }
    
    /// Creates an expandable card with only hero content (no info panel).
    public init(
        id: TransitionID,
        namespace: Namespace.ID,
        isExpanded: Binding<Bool>,
        expansionMode: ExpansionMode = .overlay,
        expansionTarget: ExpansionTarget? = .fullView,
        dimBackground: Bool = true,
        backgroundOpacity: Double = 0.5,
        showCloseButton: Bool = true,
        heroContentAlignment: TransitionAlignment = .centered,
        heroIconScale: CGFloat = 1.0,
        heroTextScale: CGFloat = 1.0,
        backgroundGradient: [Color] = [
            Color(red: 0.4, green: 0.6, blue: 1.0),
            Color(red: 0.6, green: 0.4, blue: 1.0),
            Color(red: 0.5, green: 0.5, blue: 1.0)
        ],
        cornerRadius: (collapsed: CGFloat, expanded: CGFloat) = (20, 32),
        shadowRadius: (collapsed: CGFloat, expanded: CGFloat) = (15, 30),
        @ViewBuilder heroContent: @escaping (Bool) -> HeroContent
    ) where InfoPanel == EmptyView {
        self.id = id
        self.namespace = namespace
        self._isExpanded = isExpanded
        self.expansionMode = expansionMode
        self.expansionTarget = expansionTarget
        self.dimBackground = dimBackground
        self.backgroundOpacity = backgroundOpacity
        self.showCloseButton = showCloseButton
        self.heroContentAlignment = heroContentAlignment
        self.infoPanelAlignment = TransitionAlignment(source: .bottom, destination: .bottom)
        self.infoPanelVisibility = .destinationOnly
        self.infoPanelSpacing = 16
        self.infoPanelLayout = nil
        self.heroIconScale = heroIconScale
        self.heroTextScale = heroTextScale
        self.backgroundGradient = backgroundGradient
        self.cornerRadius = cornerRadius
        self.shadowRadius = shadowRadius
        self.heroContent = heroContent
        self.infoPanel = nil
    }
    
    // MARK: - Body
    
    public var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: backgroundGradient,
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
        .cornerRadius(cardCornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: cardCornerRadius)
                .stroke(.white.opacity(0.3), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(0.3),
            radius: cardShadowRadius,
            x: 0,
            y: isExpanded ? 20 : 10
        )
        // Hero content overlay
        .overlay(alignment: heroContentAlignment.alignment(for: isExpanded)) {
            heroContent(isExpanded)
                .padding(isExpanded ? 40 : 16)
        }
        // Info panel overlay
        .overlay(alignment: infoPanelAlignment.alignment(for: isExpanded)) {
            if shouldShowInfoPanel, let infoPanelBuilder = infoPanel {
                if let layout = infoPanelLayout {
                    // Use smart layout system
                    infoPanelBuilder()
                        .infoPanelLayout(layout)
                        .transition(.opacity.combined(with: .scale))
                } else {
                    // Use legacy padding-based layout
                    infoPanelBuilder()
                        .padding(infoPanelPadding)
                        .transition(.opacity.combined(with: .scale))
                }
            }
        }
        .matchedTransition(id: id, in: namespace)
    }
    
    // MARK: - Computed Properties
    
    private var cardCornerRadius: CGFloat {
        if isExpanded && expansionTarget == .fullScreen {
            return 0
        }
        return isExpanded ? cornerRadius.expanded : cornerRadius.collapsed
    }
    
    private var cardShadowRadius: CGFloat {
        isExpanded ? shadowRadius.expanded : shadowRadius.collapsed
    }
    
    private var shouldShowInfoPanel: Bool {
        infoPanelVisibility.shouldShow(isExpanded: isExpanded)
    }
    
    private var infoPanelPadding: EdgeInsets {
        let currentAlignment = infoPanelAlignment.alignment(for: isExpanded)
        return currentAlignment.padding(spacing: infoPanelSpacing)
    }
}

