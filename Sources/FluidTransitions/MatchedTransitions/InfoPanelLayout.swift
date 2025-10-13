import SwiftUI

// MARK: - Info Panel Layout System

/// A smart layout system for positioning and sizing info panels within expandable cards.
///
/// This system provides rule-based layout strategies that adapt to available space,
/// ensuring info panels are properly sized and positioned without overlapping hero content.
///
/// Example:
/// ```swift
/// InfoPanelLayout(
///     mode: .flexible(maxHeight: 200),
///     position: .bottom,
///     constraints: .init(minHeight: 60, maxHeight: 300)
/// )
/// ```
public struct InfoPanelLayout: Sendable {
    // MARK: - Properties
    
    /// The layout mode determining how the panel occupies space.
    public let mode: LayoutMode
    
    /// The position of the info panel relative to the card.
    public let position: Position
    
    /// Constraints that govern the panel's size.
    public let constraints: Constraints
    
    /// Spacing from the card edges.
    public let edgeInsets: EdgeInsets
    
    /// Whether the panel should animate size changes.
    public let animatesSizeChanges: Bool
    
    // MARK: - Initialization
    
    /// Creates a new info panel layout configuration.
    ///
    /// - Parameters:
    ///   - mode: The layout mode (default: .flexible())
    ///   - position: The panel position (default: .bottom)
    ///   - constraints: Size constraints (default: reasonable defaults)
    ///   - edgeInsets: Spacing from edges (default: 16pt all sides)
    ///   - animatesSizeChanges: Animate size changes (default: true)
    public init(
        mode: LayoutMode = .flexible(),
        position: Position = .bottom,
        constraints: Constraints = .default,
        edgeInsets: EdgeInsets = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16),
        animatesSizeChanges: Bool = true
    ) {
        self.mode = mode
        self.position = position
        self.constraints = constraints
        self.edgeInsets = edgeInsets
        self.animatesSizeChanges = animatesSizeChanges
    }
}

// MARK: - Layout Mode

extension InfoPanelLayout {
    /// Defines how the info panel should occupy available space.
    public enum LayoutMode: Sendable {
        /// Takes only the natural size of its content.
        case compact
        
        /// Grows to fill available space up to a maximum.
        case flexible(maxHeight: CGFloat? = nil, maxWidth: CGFloat? = nil)
        
        /// Fills all available space after hero content.
        case fill
        
        /// Fixed size regardless of available space.
        case fixed(width: CGFloat?, height: CGFloat?)
        
        /// Takes a percentage of available space.
        case percentage(height: CGFloat, width: CGFloat = 1.0)
        
        /// Adaptive based on content size and available space.
        case adaptive(priority: LayoutPriority = .standard)
        
        /// Calculates the ideal size given available space and content size.
        ///
        /// - Parameters:
        ///   - availableSize: The space available for the info panel
        ///   - contentSize: The natural size of the panel's content
        ///   - constraints: Size constraints to respect
        /// - Returns: The calculated size for the panel
        public func calculateSize(
            availableSize: CGSize,
            contentSize: CGSize,
            constraints: Constraints
        ) -> CGSize {
            var width: CGFloat
            var height: CGFloat
            
            switch self {
            case .compact:
                width = contentSize.width
                height = contentSize.height
                
            case .flexible(let maxH, let maxW):
                width = min(contentSize.width, maxW ?? availableSize.width)
                height = min(contentSize.height, maxH ?? availableSize.height)
                
            case .fill:
                width = availableSize.width
                height = availableSize.height
                
            case .fixed(let w, let h):
                width = w ?? contentSize.width
                height = h ?? contentSize.height
                
            case .percentage(let heightPercent, let widthPercent):
                width = availableSize.width * widthPercent
                height = availableSize.height * heightPercent
                
            case .adaptive(let priority):
                // Smart adaptive sizing based on content and priority
                switch priority {
                case .low:
                    // Favor compactness
                    width = min(contentSize.width, availableSize.width * 0.7)
                    height = min(contentSize.height, availableSize.height * 0.3)
                case .standard:
                    // Balance between content and space
                    width = min(contentSize.width, availableSize.width * 0.9)
                    height = min(contentSize.height, availableSize.height * 0.5)
                case .high:
                    // Use more space
                    width = min(contentSize.width * 1.2, availableSize.width)
                    height = min(contentSize.height * 1.5, availableSize.height * 0.7)
                }
            }
            
            // Apply constraints
            width = max(constraints.minWidth ?? 0, min(width, constraints.maxWidth ?? .infinity))
            height = max(constraints.minHeight ?? 0, min(height, constraints.maxHeight ?? .infinity))
            
            return CGSize(width: width, height: height)
        }
    }
}

// MARK: - Position

extension InfoPanelLayout {
    /// The position of the info panel within the card.
    public enum Position: String, CaseIterable, Identifiable, Sendable {
        case top
        case bottom
        case leading
        case trailing
        case topLeading
        case topTrailing
        case bottomLeading
        case bottomTrailing
        case center
        case overlay  // Floating overlay that doesn't push hero content
        
        public var id: String { rawValue }
        
        /// Converts to SwiftUI Alignment.
        public var alignment: Alignment {
            switch self {
            case .top: return .top
            case .bottom: return .bottom
            case .leading: return .leading
            case .trailing: return .trailing
            case .topLeading: return .topLeading
            case .topTrailing: return .topTrailing
            case .bottomLeading: return .bottomLeading
            case .bottomTrailing: return .bottomTrailing
            case .center: return .center
            case .overlay: return .center
            }
        }
        
        /// Whether this position allows the panel to float over content.
        public var isFloating: Bool {
            switch self {
            case .overlay:
                return true
            default:
                return false
            }
        }
        
        /// The primary axis for this position.
        public var axis: Axis {
            switch self {
            case .top, .bottom:
                return .vertical
            case .leading, .trailing:
                return .horizontal
            case .topLeading, .topTrailing, .bottomLeading, .bottomTrailing:
                return .vertical  // Default to vertical for corners
            case .center, .overlay:
                return .vertical
            }
        }
    }
}

// MARK: - Constraints

extension InfoPanelLayout {
    /// Size constraints for the info panel.
    public struct Constraints: Sendable {
        public let minWidth: CGFloat?
        public let maxWidth: CGFloat?
        public let minHeight: CGFloat?
        public let maxHeight: CGFloat?
        public let aspectRatio: CGFloat?  // width / height
        public let priority: LayoutPriority
        
        /// Creates new constraints.
        public init(
            minWidth: CGFloat? = nil,
            maxWidth: CGFloat? = nil,
            minHeight: CGFloat? = nil,
            maxHeight: CGFloat? = nil,
            aspectRatio: CGFloat? = nil,
            priority: LayoutPriority = .standard
        ) {
            self.minWidth = minWidth
            self.maxWidth = maxWidth
            self.minHeight = minHeight
            self.maxHeight = maxHeight
            self.aspectRatio = aspectRatio
            self.priority = priority
        }
        
        /// Default constraints with reasonable values.
        public static let `default` = Constraints(
            minHeight: 44,  // Minimum tap target size
            maxHeight: 300,
            priority: .standard
        )
        
        /// Compact constraints for minimal space usage.
        public static let compact = Constraints(
            minHeight: 32,
            maxHeight: 100,
            priority: .low
        )
        
        /// Spacious constraints for generous space usage.
        public static let spacious = Constraints(
            minHeight: 60,
            maxHeight: 500,
            priority: .high
        )
        
        /// No constraints - panel can be any size.
        public static let unconstrained = Constraints(
            minWidth: nil,
            maxWidth: nil,
            minHeight: nil,
            maxHeight: nil,
            priority: .standard
        )
    }
}

// MARK: - Layout Priority

extension InfoPanelLayout {
    /// Priority level for layout calculations.
    public enum LayoutPriority: Sendable {
        case low      // Favor compactness, minimal space usage
        case standard // Balance between content and available space
        case high     // Favor spaciousness, generous space usage
        
        /// The weighting factor for this priority.
        public var weight: CGFloat {
            switch self {
            case .low: return 0.3
            case .standard: return 0.5
            case .high: return 0.7
            }
        }
    }
}

// MARK: - Common Presets

extension InfoPanelLayout {
    /// Bottom action bar - compact, fixed position.
    public static let actionBar = InfoPanelLayout(
        mode: .compact,
        position: .bottom,
        constraints: Constraints(
            minHeight: 44,
            maxHeight: 80
        ),
        edgeInsets: EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16)
    )
    
    /// Flexible bottom panel that grows with content.
    public static let flexibleBottom = InfoPanelLayout(
        mode: .flexible(maxHeight: 200),
        position: .bottom,
        constraints: .default
    )
    
    /// Floating overlay in the center.
    public static let centerOverlay = InfoPanelLayout(
        mode: .compact,
        position: .overlay,
        constraints: Constraints(
            maxWidth: 300,
            maxHeight: 200
        ),
        edgeInsets: EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)
    )
    
    /// Top metadata bar.
    public static let topBar = InfoPanelLayout(
        mode: .compact,
        position: .top,
        constraints: Constraints(
            minHeight: 32,
            maxHeight: 60
        ),
        edgeInsets: EdgeInsets(top: 16, leading: 16, bottom: 0, trailing: 16)
    )
    
    /// Trailing sidebar.
    public static let sidebar = InfoPanelLayout(
        mode: .flexible(maxWidth: 200),
        position: .trailing,
        constraints: Constraints(
            minWidth: 80,
            maxWidth: 250
        )
    )
    
    /// Full width panel at bottom that fills available space.
    public static let fullWidthBottom = InfoPanelLayout(
        mode: .fill,
        position: .bottom,
        constraints: Constraints(
            minHeight: 100,
            maxHeight: 400
        ),
        edgeInsets: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
    )
    
    /// Adaptive panel that responds to content and space.
    public static let adaptive = InfoPanelLayout(
        mode: .adaptive(priority: .standard),
        position: .bottom,
        constraints: .default
    )
}

// MARK: - View Modifier

extension View {
    /// Applies info panel layout configuration to a view.
    ///
    /// This modifier wraps the view and applies the layout rules defined
    /// in the InfoPanelLayout configuration.
    ///
    /// - Parameter layout: The layout configuration to apply
    /// - Returns: A view with layout configuration applied
    public func infoPanelLayout(_ layout: InfoPanelLayout) -> some View {
        self.modifier(InfoPanelLayoutModifier(layout: layout))
    }
}

/// Internal modifier that applies info panel layout rules.
struct InfoPanelLayoutModifier: ViewModifier {
    let layout: InfoPanelLayout
    
    @State private var contentSize: CGSize = .zero
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            let availableSize = CGSize(
                width: geometry.size.width - layout.edgeInsets.leading - layout.edgeInsets.trailing,
                height: geometry.size.height - layout.edgeInsets.top - layout.edgeInsets.bottom
            )
            
            let calculatedSize = layout.mode.calculateSize(
                availableSize: availableSize,
                contentSize: contentSize,
                constraints: layout.constraints
            )
            
            content
                .background(
                    GeometryReader { contentGeometry in
                        Color.clear.onAppear {
                            contentSize = contentGeometry.size
                        }
                        .onChange(of: contentGeometry.size) { newSize in
                            if layout.animatesSizeChanges {
                                withAnimation(.spring(duration: 0.3)) {
                                    contentSize = newSize
                                }
                            } else {
                                contentSize = newSize
                            }
                        }
                    }
                )
                .frame(
                    width: calculatedSize.width,
                    height: calculatedSize.height,
                    alignment: layout.position.alignment
                )
                .padding(layout.edgeInsets)
        }
    }
}

// MARK: - Layout Calculator

/// Utility for calculating info panel layouts.
public struct InfoPanelLayoutCalculator {
    /// Calculates the available space for an info panel given card and hero sizes.
    ///
    /// - Parameters:
    ///   - cardSize: Total size of the card
    ///   - heroSize: Size occupied by hero content
    ///   - position: Position of the info panel
    ///   - heroAlignment: Alignment of the hero content
    /// - Returns: The available space for the info panel
    public static func calculateAvailableSpace(
        cardSize: CGSize,
        heroSize: CGSize,
        position: InfoPanelLayout.Position,
        heroAlignment: Alignment
    ) -> CGSize {
        var availableWidth = cardSize.width
        var availableHeight = cardSize.height
        
        // Subtract hero content size based on position and alignment
        switch position.axis {
        case .vertical:
            // Info panel shares vertical space with hero
            availableHeight = max(0, cardSize.height - heroSize.height)
        case .horizontal:
            // Info panel shares horizontal space with hero
            availableWidth = max(0, cardSize.width - heroSize.width)
        }
        
        return CGSize(width: availableWidth, height: availableHeight)
    }
    
    /// Determines if the info panel will overlap with hero content.
    ///
    /// - Parameters:
    ///   - panelFrame: The frame of the info panel
    ///   - heroFrame: The frame of the hero content
    /// - Returns: True if the frames overlap
    public static func hasOverlap(
        panelFrame: CGRect,
        heroFrame: CGRect
    ) -> Bool {
        return panelFrame.intersects(heroFrame)
    }
}

