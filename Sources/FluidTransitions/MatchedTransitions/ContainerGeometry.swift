import SwiftUI

// MARK: - Container Geometry Environment

/// Stores the geometry of an expansion container view
public struct ContainerGeometry: Equatable {
    public let size: CGSize
    public let safeAreaInsets: EdgeInsets
    
    public static let zero = ContainerGeometry(
        size: .zero,
        safeAreaInsets: EdgeInsets()
    )
}

/// Environment key for container geometry
private struct ContainerGeometryKey: EnvironmentKey {
    static let defaultValue: ContainerGeometry = .zero
}

private struct ContainerHasRenderedKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

extension EnvironmentValues {
    /// The geometry of the expansion container view
    var containerGeometry: ContainerGeometry {
        get { self[ContainerGeometryKey.self] }
        set { self[ContainerGeometryKey.self] = newValue }
    }
    
    /// Whether the container view has completed its first render
    var containerHasRendered: Bool {
        get { self[ContainerHasRenderedKey.self] }
        set { self[ContainerHasRenderedKey.self] = newValue }
    }
}

// MARK: - Container View Modifier

public extension View {
    /// Marks this view as an expansion container and captures its geometry.
    ///
    /// Use this modifier to wrap a container view that holds expandable content.
    /// The container's geometry will be available to child views and shown in debug overlays.
    ///
    /// Example:
    /// ```swift
    /// VStack {
    ///     HeroView()
    ///         .expansionContainer(...)
    /// }
    /// .frame(maxWidth: .infinity, height: 300)
    /// .expansionContainerView()  // Defines container bounds
    /// ```
    ///
    /// - Returns: A view that provides container geometry to its children
    func expansionContainerView() -> some View {
        self.modifier(ExpansionContainerViewModifier())
    }
}

/// Internal modifier that captures and provides container geometry
/// This modifier ONLY captures geometry data - it does NOT manipulate layout
struct ExpansionContainerViewModifier: ViewModifier {
    @State private var containerGeometry: ContainerGeometry = .zero
    @State private var hasRendered = false
    
    /// Minimum change threshold to trigger geometry update (in points)
    /// This prevents excessive re-renders during incremental size changes
    private let updateThreshold: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        let _ = FTLogger.debug("🔵 ExpansionContainerViewModifier: Rendering with captured geometry", context: [
            "containerGeometry.size": "\(containerGeometry.size.width)×\(containerGeometry.size.height)"
        ])
        
        content
            .background(
                GeometryReader { geometry in
                    let _ = FTLogger.debug("🟢 ExpansionContainerViewModifier: Background GeometryReader measuring", context: [
                        "geometry.size": "\(geometry.size.width)×\(geometry.size.height)",
                        "geometry.frame(in: .local)": "\(geometry.frame(in: .local))",
                        "geometry.frame(in: .global)": "\(geometry.frame(in: .global))",
                        "safeAreaInsets": "\(geometry.safeAreaInsets)"
                    ])
                    
                    Color.clear
                        .onAppear {
                            let newGeometry = ContainerGeometry(
                                size: geometry.size,
                                safeAreaInsets: geometry.safeAreaInsets
                            )
                            FTLogger.debug("🟡 ExpansionContainerViewModifier: Setting container geometry", context: [
                                "size": "\(newGeometry.size.width)×\(newGeometry.size.height)"
                            ])
                            containerGeometry = newGeometry
                            hasRendered = true
                        }
                        .onChange(of: geometry.size) { newValue in
                            // Only update if change exceeds threshold (performance optimization)
                            let widthDelta = abs(newValue.width - containerGeometry.size.width)
                            let heightDelta = abs(newValue.height - containerGeometry.size.height)
                            
                            guard widthDelta > updateThreshold || heightDelta > updateThreshold else {
                                FTLogger.verbose("📊 ExpansionContainerViewModifier: Skipping update (below threshold)", context: [
                                    "widthDelta": widthDelta,
                                    "heightDelta": heightDelta,
                                    "threshold": updateThreshold
                                ])
                                return
                            }
                            
                            let newGeometry = ContainerGeometry(
                                size: newValue,
                                safeAreaInsets: geometry.safeAreaInsets
                            )
                            FTLogger.debug("🟠 ExpansionContainerViewModifier: Updating container geometry", context: [
                                "newSize": "\(newValue.width)×\(newValue.height)",
                                "widthDelta": widthDelta,
                                "heightDelta": heightDelta
                            ])
                            containerGeometry = newGeometry
                        }
                }
            )
            .environment(\.containerGeometry, containerGeometry)
            .environment(\.containerHasRendered, hasRendered)
    }
}

// MARK: - Preference Keys

private struct ContainerSizePreferenceKey: PreferenceKey {
    static var defaultValue: CGSize = .zero
    static func reduce(value: inout CGSize, nextValue: () -> CGSize) {
        value = nextValue()
    }
}

private struct ContainerSafeAreaPreferenceKey: PreferenceKey {
    static var defaultValue: EdgeInsets = EdgeInsets()
    static func reduce(value: inout EdgeInsets, nextValue: () -> EdgeInsets) {
        value = nextValue()
    }
}

