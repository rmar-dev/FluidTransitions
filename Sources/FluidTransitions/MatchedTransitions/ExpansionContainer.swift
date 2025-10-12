import SwiftUI

// MARK: - Expansion Container

/// A container that manages expansion mode behavior for matched transitions.
///
/// This view modifier handles the presentation logic for different expansion modes,
/// including push content and overlay modes.
///
/// Example:
/// ```swift
/// YourView()
///     .expansionContainer(
///         mode: .overlay,
///         isExpanded: $isExpanded,
///         target: .fullScreen,
///         dimBackground: true
///     )
/// ```
public extension View {
    /// Wraps a view with expansion mode behavior.
    ///
    /// - Parameters:
    ///   - mode: The expansion mode to use
    ///   - isExpanded: Binding to the expansion state
    ///   - target: The target size for expansion (default: nil, uses view's natural size)
    ///   - dimBackground: Whether to dim the background in overlay mode (default: true)
    ///   - backgroundOpacity: The opacity of the dimmed background (default: 0.5)
    ///   - showCloseButton: Whether to show a close button in overlay mode (default: true)
    ///   - onDismiss: Optional callback when overlay is dismissed
    /// - Returns: A view configured for the specified expansion mode
    func expansionContainer(
        mode: ExpansionMode,
        isExpanded: Binding<Bool>,
        target: ExpansionTarget? = nil,
        dimBackground: Bool = true,
        backgroundOpacity: Double = 0.5,
        showCloseButton: Bool = true,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        self.modifier(
            ExpansionContainerModifier(
                mode: mode,
                isExpanded: isExpanded,
                target: target,
                dimBackground: dimBackground,
                backgroundOpacity: backgroundOpacity,
                showCloseButton: showCloseButton,
                onDismiss: onDismiss
            )
        )
    }
}

/// Internal view modifier for expansion container behavior.
struct ExpansionContainerModifier: ViewModifier {
    let mode: ExpansionMode
    @Binding var isExpanded: Bool
    let target: ExpansionTarget?
    let dimBackground: Bool
    let backgroundOpacity: Double
    let showCloseButton: Bool
    let onDismiss: (() -> Void)?
    
    @Environment(\.screenSize) var environmentScreenSize
    @Environment(\.containerGeometry) var containerGeometry
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            let viewGeometry = ViewGeometry(
                from: geometry,
                screenSize: environmentScreenSize != .zero ? environmentScreenSize : geometry.size
            )
            
            // Force overlay mode for .fullScreen target
            let effectiveMode: ExpansionMode = (target == .fullScreen) ? .overlay : mode
            
            // Calculate offset to move to global screen origin (0,0)
            let globalFrame = geometry.frame(in: .global)
            let offsetToScreenOrigin = CGSize(
                width: -globalFrame.minX,
                height: -globalFrame.minY
            )
            
            let _ = FTLogger.debug("ExpansionContainer rendering", context: [
                "mode": String(describing: mode),
                "effectiveMode": String(describing: effectiveMode),
                "target": String(describing: target),
                "isExpanded": isExpanded,
                "geometry.size": "\(geometry.size.width)×\(geometry.size.height)",
                "containerGeometry.size": "\(containerGeometry.size.width)×\(containerGeometry.size.height)",
                "screenSize": "\(viewGeometry.fullScreenSize.width)×\(viewGeometry.fullScreenSize.height)",
                "global.minX": globalFrame.minX,
                "global.minY": globalFrame.minY,
                "offsetToOrigin": "\(offsetToScreenOrigin.width), \(offsetToScreenOrigin.height)"
            ])
            
            switch effectiveMode {
            case .pushContent:
                // Content is part of the layout
                applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToOrigin: .zero)
                
            case .overlay:
                // Content overlays on top - unified logic for all targets
                let overlaySize = target == .fullScreen ? viewGeometry.fullScreenSize : geometry.size
                
                ZStack(alignment: .topLeading) {
                    // Dimmed background when expanded (no transition = no fade, uses scale from matched geometry)
                    if isExpanded && dimBackground {
                        Color.black
                            .opacity(backgroundOpacity)
                            .frame(width: overlaySize.width, height: overlaySize.height)
                            .position(x: overlaySize.width / 2, y: overlaySize.height / 2)
                            .ignoresSafeArea()
                            .onTapGesture {
                                dismiss()
                            }
                    }
                    
                    // The actual content - truly unified positioning for ALL targets
                    Group {
                        if target == .fullScreen {
                            // Full screen with interactive dismiss gestures
                            applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToOrigin: offsetToScreenOrigin)
                                .interactiveDismiss(
                                    isPresented: $isExpanded,
                                    direction: .down,
                                    onDismiss: onDismiss
                                )
                                .interactiveNavigation(
                                    configuration: .fullScreenDismiss {
                                        FTLogger.info("Full screen: Back swipe detected - dismissing")
                                        dismiss()
                                    }
                                )
                        } else {
                            applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToOrigin: offsetToScreenOrigin)
                        }
                    }
                    
                    // Close button when expanded (not for fullScreen - uses gestures instead)
                    if isExpanded && showCloseButton && target != .fullScreen {
                        VStack {
                            HStack {
                                Spacer()
                                Button {
                                    dismiss()
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title)
                                        .foregroundStyle(.white)
                                        .shadow(radius: 4)
                                }
                                .padding()
                            }
                            Spacer()
                        }
                        .frame(width: overlaySize.width, height: overlaySize.height)
                        .position(x: overlaySize.width / 2, y: overlaySize.height / 2)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func applyTargetSize(to content: Content, viewGeometry: ViewGeometry, offsetToOrigin: CGSize) -> some View {
        if let target = target {
            let targetSize = getTargetSize(target: target, viewGeometry: viewGeometry)
            
            // Three distinct expansion behaviors:
            // 1. Push Content: Natural layout growth (no special positioning)
            // 2. Overlay (custom/fullView): Expand from CENTER symmetrically
            // 3. Full Screen: Move to origin (0,0) and fill entire screen
            
            let isFullScreenMode = (target == .fullScreen && isExpanded)
            let shouldExpandFromCenter = (mode == .overlay && !isFullScreenMode && isExpanded)
            
            // For fullView/custom/flexible targets, constrain max size to target size to respect container bounds
            // For fullScreen, use infinity to fill entire screen
            let shouldConstrainToTarget: Bool = {
                switch target {
                case .fullView, .custom, .flexible:
                    return true
                case .fullScreen:
                    return false
                }
            }()
            
            content
                .frame(
                    width: isExpanded ? targetSize.width : nil,
                    height: isExpanded ? targetSize.height : nil,
                    alignment: shouldExpandFromCenter ? .center : .topLeading  // Center for overlay, topLeading for others
                )
                .frame(
                    maxWidth: isExpanded ? (shouldConstrainToTarget ? targetSize.width : .infinity) : nil,
                    maxHeight: isExpanded ? (shouldConstrainToTarget ? targetSize.height : .infinity) : nil
                )
                .offset(
                    x: isFullScreenMode ? offsetToOrigin.width : 0,
                    y: isFullScreenMode ? offsetToOrigin.height : 0
                )
                .ignoresSafeArea(edges: isFullScreenMode ? .all : [])
        } else {
            content
        }
    }
    
    private func getTargetSize(target: ExpansionTarget, viewGeometry: ViewGeometry) -> CGSize {
        let size: CGSize
        
        switch target {
        case .custom(let customSize):
            size = customSize
            
        case .flexible(let width, let height):
            // Use container size if available, otherwise parent superview size
            let parentSize = containerGeometry.size != .zero ? containerGeometry.size : viewGeometry.fullViewSize
            size = CGSize(
                width: width ?? parentSize.width,
                height: height ?? parentSize.height
            )
            
        case .fullView:
            // Use container geometry if available, otherwise full view size
            size = containerGeometry.size != .zero ? containerGeometry.size : viewGeometry.fullViewSize
            
        case .fullScreen:
            // Use full screen size (ignores safe area)
            size = viewGeometry.fullScreenSize
        }
        
        let _ = FTLogger.debug("getTargetSize", context: [
            "target": String(describing: target),
            "containerGeometry.size": "\(containerGeometry.size.width)×\(containerGeometry.size.height)",
            "viewGeometry.fullViewSize": "\(viewGeometry.fullViewSize.width)×\(viewGeometry.fullViewSize.height)",
            "calculated size": "\(size.width)×\(size.height)"
        ])
        
        return size
    }
    
    private func dismiss() {
        isExpanded = false
        onDismiss?()
    }
}

// MARK: - View Extensions

private extension View {
    /// Conditionally applies a transformation to the view.
    @ViewBuilder
    func `if`<Transform: View>(_ condition: Bool, transform: (Self) -> Transform) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

