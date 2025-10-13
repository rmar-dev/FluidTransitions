import SwiftUI

// MARK: - View Geometry

/// A comprehensive structure that captures all geometry information for a view.
///
/// Use this to access dimensions, safe areas, screen bounds, and relative positions
/// in a type-safe, reusable way.
public struct ViewGeometry: Equatable, Sendable {
    /// The frame of the view in its local coordinate space
    public let frame: CGRect
    
    /// The size of the view
    public var size: CGSize { frame.size }
    
    /// The safe area insets for the view
    public let safeAreaInsets: EdgeInsets
    
    /// The size of the screen (edge-to-edge, ignoring safe area)
    public let screenSize: CGSize
    
    /// The bounds of the screen
    public var screenBounds: CGRect {
        CGRect(origin: .zero, size: screenSize)
    }
    
    /// The size available within the view's own safe area (not the screen's safe area)
    /// This is the view's size minus its safe area insets.
    /// For expanding to parent superview's safe area, use `fullViewSize` instead.
    public var safeSize: CGSize {
        CGSize(
            width: size.width - safeAreaInsets.leading - safeAreaInsets.trailing,
            height: size.height - safeAreaInsets.top - safeAreaInsets.bottom
        )
    }
    
    /// The frame within the safe area
    public var safeFrame: CGRect {
        CGRect(
            x: safeAreaInsets.leading,
            y: safeAreaInsets.top,
            width: safeSize.width,
            height: safeSize.height
        )
    }
    
    /// Creates a new view geometry
    public init(
        frame: CGRect,
        safeAreaInsets: EdgeInsets,
        screenSize: CGSize
    ) {
        self.frame = frame
        self.safeAreaInsets = safeAreaInsets
        self.screenSize = screenSize
    }
    
    /// Creates a view geometry from a GeometryProxy
    public init(from proxy: GeometryProxy, screenSize: CGSize? = nil) {
        self.frame = proxy.frame(in: .local)
        self.safeAreaInsets = EdgeInsets(
            top: proxy.safeAreaInsets.top,
            leading: proxy.safeAreaInsets.leading,
            bottom: proxy.safeAreaInsets.bottom,
            trailing: proxy.safeAreaInsets.trailing
        )
        
        // Try to determine screen size from the proxy or use provided value
        if let screenSize = screenSize {
            self.screenSize = screenSize
            FTLogger.verbose("ViewGeometry.init - using provided screenSize", context: [
                "width": screenSize.width,
                "height": screenSize.height,
                "proxy.size": "\(proxy.size.width)×\(proxy.size.height)"
            ])
        } else {
            // Use the global frame as an approximation
            let globalFrame = proxy.frame(in: .global)
            self.screenSize = CGSize(
                width: max(globalFrame.maxX, proxy.size.width),
                height: max(globalFrame.maxY, proxy.size.height)
            )
            FTLogger.verbose("ViewGeometry.init - calculated screenSize", context: [
                "width": self.screenSize.width,
                "height": self.screenSize.height,
                "globalFrame.maxY": globalFrame.maxY,
                "proxy.size.height": proxy.size.height
            ])
        }
    }
}

// MARK: - Geometry Calculations

public extension ViewGeometry {
    /// Calculate the center point of the view
    var center: CGPoint {
        CGPoint(x: frame.midX, y: frame.midY)
    }
    
    /// Calculate the center point within the safe area
    var safeCenter: CGPoint {
        CGPoint(x: safeFrame.midX, y: safeFrame.midY)
    }
    
    /// Returns true if the view fills the entire screen
    var isFullScreen: Bool {
        size.width >= screenSize.width && size.height >= screenSize.height
    }
    
    /// Returns true if the view respects safe area
    var respectsSafeArea: Bool {
        safeAreaInsets.top > 0 || safeAreaInsets.bottom > 0 ||
        safeAreaInsets.leading > 0 || safeAreaInsets.trailing > 0
    }
    
    /// Calculate aspect ratio
    var aspectRatio: CGFloat {
        size.width / size.height
    }
    
    /// Get the maximum dimension (width or height)
    var maxDimension: CGFloat {
        max(size.width, size.height)
    }
    
    /// Get the minimum dimension (width or height)
    var minDimension: CGFloat {
        min(size.width, size.height)
    }
    
    /// Calculate size that fills the parent superview/screen while respecting safe area.
    /// This is the screen size minus safe area insets, ensuring the view expands to at least
    /// the size of the parent container. Used by `.fullView` expansion target.
    var fullViewSize: CGSize {
        CGSize(
            width: screenSize.width - safeAreaInsets.leading - safeAreaInsets.trailing,
            height: screenSize.height - safeAreaInsets.top - safeAreaInsets.bottom
        )
    }
    
    /// Calculate size that fills the entire screen (ignoring safe area)
    var fullScreenSize: CGSize {
        screenSize
    }
    
    /// Calculate a scaled size maintaining aspect ratio
    func scaledSize(toFit targetSize: CGSize) -> CGSize {
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let scale = min(widthRatio, heightRatio)
        
        return CGSize(
            width: size.width * scale,
            height: size.height * scale
        )
    }
    
    /// Calculate a scaled size maintaining aspect ratio (fill)
    func scaledSize(toFill targetSize: CGSize) -> CGSize {
        let widthRatio = targetSize.width / size.width
        let heightRatio = targetSize.height / size.height
        let scale = max(widthRatio, heightRatio)
        
        return CGSize(
            width: size.width * scale,
            height: size.height * scale
        )
    }
}

// MARK: - Geometry Preference Key

struct GeometryPreferenceKey: PreferenceKey {
    static var defaultValue: ViewGeometry?
    
    static func reduce(value: inout ViewGeometry?, nextValue: () -> ViewGeometry?) {
        value = nextValue() ?? value
    }
}

// MARK: - Geometry Reader Modifier

/// A view modifier that captures and provides geometry information
public struct GeometryCapture: ViewModifier {
    @Binding var geometry: ViewGeometry?
    let coordinateSpace: CoordinateSpace
    
    public func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .preference(
                            key: GeometryPreferenceKey.self,
                            value: ViewGeometry(from: proxy)
                        )
                        .onAppear {
                            geometry = ViewGeometry(from: proxy)
                        }
                        .onChange(of: proxy.size) { _ in
                            geometry = ViewGeometry(from: proxy)
                        }
                }
            )
    }
}

// MARK: - View Extensions

public extension View {
    /// Captures the geometry of the view
    ///
    /// - Parameter geometry: A binding to store the captured geometry
    /// - Returns: A view with geometry capture
    ///
    /// Example:
    /// ```swift
    /// @State private var geometry: ViewGeometry?
    ///
    /// var body: some View {
    ///     MyView()
    ///         .captureGeometry($geometry)
    /// }
    /// ```
    func captureGeometry(_ geometry: Binding<ViewGeometry?>) -> some View {
        self.modifier(GeometryCapture(geometry: geometry, coordinateSpace: .local))
    }
    
    /// Reads geometry and provides it to a builder closure
    ///
    /// - Parameter content: A closure that receives the geometry and returns a view
    /// - Returns: A view built with geometry information
    ///
    /// Example:
    /// ```swift
    /// MyView()
    ///     .readGeometry { geometry in
    ///         if geometry.isFullScreen {
    ///             FullScreenContent()
    ///         } else {
    ///             CompactContent()
    ///         }
    ///     }
    /// ```
    func readGeometry<Content: View>(
        @ViewBuilder content: @escaping (ViewGeometry) -> Content
    ) -> some View {
        GeometryReader { proxy in
            let geometry = ViewGeometry(from: proxy)
            content(geometry)
        }
    }
    
    /// Provides geometry through the environment
    ///
    /// - Parameter geometry: The geometry to inject
    /// - Returns: A view with geometry in the environment
    func geometryEnvironment(_ geometry: ViewGeometry) -> some View {
        self.environment(\.viewGeometry, geometry)
    }
}

// MARK: - Screen Size Provider

/// A view that provides screen size information to child views
public struct ScreenSizeProvider<Content: View>: View {
    let content: Content
    @State private var screenSize: CGSize = .zero
    
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let globalFrame = geometry.frame(in: .global)
            let safeArea = geometry.safeAreaInsets
            
            // Calculate TRUE screen size including safe area insets
            // The screen extends beyond the safe area to include status bar and home indicator
            let trueScreenSize = CGSize(
                width: geometry.size.width + safeArea.leading + safeArea.trailing,
                height: geometry.size.height + safeArea.top + safeArea.bottom
            )
            
            content
                .environment(\.screenSize, trueScreenSize)
                .onAppear {
                    screenSize = trueScreenSize
                    
                    FTLogger.info("ScreenSizeProvider.onAppear", context: [
                        "trueScreen.width": trueScreenSize.width,
                        "trueScreen.height": trueScreenSize.height,
                        "geometry.size.width": geometry.size.width,
                        "geometry.size.height": geometry.size.height,
                        "safeArea.top": geometry.safeAreaInsets.top,
                        "safeArea.bottom": geometry.safeAreaInsets.bottom,
                        "global.minY": globalFrame.minY,
                        "global.maxY": globalFrame.maxY
                    ])
                }
                .onChange(of: geometry.size) { newSize in
                    let newSafeArea = geometry.safeAreaInsets
                    let newTrueScreenSize = CGSize(
                        width: newSize.width + newSafeArea.leading + newSafeArea.trailing,
                        height: newSize.height + newSafeArea.top + newSafeArea.bottom
                    )
                    screenSize = newTrueScreenSize
                    FTLogger.debug("ScreenSizeProvider.onChange", context: [
                        "trueScreen.width": newTrueScreenSize.width,
                        "trueScreen.height": newTrueScreenSize.height,
                        "geometry.width": newSize.width,
                        "geometry.height": newSize.height,
                        "safeArea.top": newSafeArea.top,
                        "safeArea.bottom": newSafeArea.bottom
                    ])
                }
        }
    }
}

// MARK: - Environment Values

private struct ViewGeometryKey: EnvironmentKey {
    static let defaultValue: ViewGeometry? = nil
}

private struct ScreenSizeKey: EnvironmentKey {
    static let defaultValue: CGSize = .zero
}

public extension EnvironmentValues {
    /// The current view geometry from the environment
    var viewGeometry: ViewGeometry? {
        get { self[ViewGeometryKey.self] }
        set { self[ViewGeometryKey.self] = newValue }
    }
    
    /// The screen size from the environment
    var screenSize: CGSize {
        get { self[ScreenSizeKey.self] }
        set { self[ScreenSizeKey.self] = newValue }
    }
}

// MARK: - Geometry Helpers

public extension ViewGeometry {
    /// Common preset sizes
    enum PresetSize {
        case fullScreen
        case fullView
        case halfScreen
        case halfView
        case quarterScreen
        case quarterView
        case custom(CGSize)
        
        func size(in geometry: ViewGeometry) -> CGSize {
            switch self {
            case .fullScreen:
                return geometry.fullScreenSize
            case .fullView:
                return geometry.fullViewSize
            case .halfScreen:
                return CGSize(
                    width: geometry.screenSize.width,
                    height: geometry.screenSize.height / 2
                )
            case .halfView:
                return CGSize(
                    width: geometry.safeSize.width,
                    height: geometry.safeSize.height / 2
                )
            case .quarterScreen:
                return CGSize(
                    width: geometry.screenSize.width / 2,
                    height: geometry.screenSize.height / 2
                )
            case .quarterView:
                return CGSize(
                    width: geometry.safeSize.width / 2,
                    height: geometry.safeSize.height / 2
                )
            case .custom(let size):
                return size
            }
        }
    }
    
    /// Calculate a size based on a preset
    func size(for preset: PresetSize) -> CGSize {
        preset.size(in: self)
    }
}

// MARK: - Relative Geometry

/// Calculate geometry relative to another view
public struct RelativeGeometry: Equatable, Sendable {
    /// The source view geometry
    public let source: ViewGeometry
    
    /// The target view geometry
    public let target: ViewGeometry
    
    /// The offset from source to target
    public var offset: CGSize {
        CGSize(
            width: target.frame.midX - source.frame.midX,
            height: target.frame.midY - source.frame.midY
        )
    }
    
    /// The scale factor from source to target
    public var scale: CGSize {
        CGSize(
            width: target.size.width / source.size.width,
            height: target.size.height / source.size.height
        )
    }
    
    /// The uniform scale factor (uses the smaller of width/height scale)
    public var uniformScale: CGFloat {
        min(scale.width, scale.height)
    }
    
    /// The distance between centers
    public var distance: CGFloat {
        let dx = target.center.x - source.center.x
        let dy = target.center.y - source.center.y
        return sqrt(dx * dx + dy * dy)
    }
    
    /// Creates a relative geometry
    public init(from source: ViewGeometry, to target: ViewGeometry) {
        self.source = source
        self.target = target
    }
}

