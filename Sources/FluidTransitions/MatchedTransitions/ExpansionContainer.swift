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
    @Environment(\.containerHasRendered) var containerHasRendered
    
    func body(content: Content) -> some View {
        GeometryReader { geometry in
            let viewGeometry = ViewGeometry(
                from: geometry,
                screenSize: environmentScreenSize != .zero ? environmentScreenSize : geometry.size
            )
            
            // Force overlay mode for .fullScreen target
            let effectiveMode: ExpansionMode = (target == .fullScreen) ? .overlay : mode
            
            // Accessibility configuration
            let accessibilityLabel = isExpanded ? "Expanded view" : "Collapsed view"
            let accessibilityHint = isExpanded ? "Double tap to collapse" : "Double tap to expand"
            
            // Calculate positions for center-based full screen expansion
            let globalFrame = geometry.frame(in: .global)
            let screenSize = viewGeometry.fullScreenSize
            
            // Current center of the card in global coordinates
            let currentCenter = CGPoint(
                x: globalFrame.midX,
                y: globalFrame.midY
            )
            
            // Target center for full screen (screen center)
            let screenCenter = CGPoint(
                x: screenSize.width / 2,
                y: screenSize.height / 2
            )
            
            // Offset to move from current center to screen center
            let offsetToScreenCenter = CGSize(
                width: screenCenter.x - currentCenter.x,
                height: screenCenter.y - currentCenter.y
            )
            
            let _ = FTLogger.debug("ExpansionContainer rendering", context: [
                "mode": String(describing: mode),
                "effectiveMode": String(describing: effectiveMode),
                "target": String(describing: target),
                "isExpanded": isExpanded,
                "geometry.size": "\(geometry.size.width)×\(geometry.size.height)",
                "containerGeometry.size": "\(containerGeometry.size.width)×\(containerGeometry.size.height)",
                "screenSize": "\(viewGeometry.fullScreenSize.width)×\(viewGeometry.fullScreenSize.height)",
                "currentCenter": "\(currentCenter.x), \(currentCenter.y)",
                "screenCenter": "\(screenCenter.x), \(screenCenter.y)",
                "offsetToCenter": "\(offsetToScreenCenter.width), \(offsetToScreenCenter.height)"
            ])
            
            switch effectiveMode {
            case .pushContent:
                // Content is part of the layout (no offset needed)
                applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToCenter: .zero)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(accessibilityLabel)
                    .accessibilityHint(accessibilityHint)
                    .accessibilityAddTraits(isExpanded ? [.isSelected] : [])
                    .accessibilityRemoveTraits(isExpanded ? [] : [.isSelected])
                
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
                            .accessibilityLabel("Dismiss overlay")
                            .accessibilityHint("Tap to close expanded view")
                            .accessibilityAddTraits(.isButton)
                    }
                    
                    // The actual content - truly unified positioning for ALL targets
                    Group {
                        if target == .fullScreen {
                            // Full screen with interactive dismiss gestures
                            applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToCenter: offsetToScreenCenter)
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
                                .accessibilityElement(children: .contain)
                                .accessibilityLabel(accessibilityLabel)
                                .accessibilityHint("Swipe down or back to dismiss")
                                .accessibilityAddTraits([.isModal])
                        } else {
                            applyTargetSize(to: content, viewGeometry: viewGeometry, offsetToCenter: offsetToScreenCenter)
                                .accessibilityElement(children: .contain)
                                .accessibilityLabel(accessibilityLabel)
                                .accessibilityHint(accessibilityHint)
                                .accessibilityAddTraits(isExpanded ? [.isSelected] : [])
                                .accessibilityRemoveTraits(isExpanded ? [] : [.isSelected])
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
                                .accessibilityLabel("Close")
                                .accessibilityHint("Collapse expanded view")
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
    private func applyTargetSize(to content: Content, viewGeometry: ViewGeometry, offsetToCenter: CGSize) -> some View {
        if let target = target {
            let targetSize = getTargetSize(target: target, viewGeometry: viewGeometry)
            
            // Three distinct expansion behaviors:
            // 1. Push Content: Natural layout growth (no special positioning)
            // 2. Overlay (custom/fullView): Expand from CENTER symmetrically
            // 3. Full Screen: Expand from current center to screen center
            
            let isFullScreenMode = (target == .fullScreen && isExpanded)
            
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
                    alignment: .center
                )
                .frame(
                    maxWidth: isExpanded ? (shouldConstrainToTarget ? targetSize.width : .infinity) : nil,
                    maxHeight: isExpanded ? (shouldConstrainToTarget ? targetSize.height : .infinity) : nil,
                    alignment: .center
                )
                .offset(
                    x: isFullScreenMode ? offsetToCenter.width : 0,
                    y: isFullScreenMode ? offsetToCenter.height : 0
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
            
            #if DEBUG
            // Validate custom size
            if customSize.width <= 0 || customSize.height <= 0 {
                assertionFailure("ExpansionTarget.custom: Invalid size (\(customSize.width)×\(customSize.height)). Width and height must be positive.")
            }
            #endif
            
        case .flexible(let width, let height):
            // Use container size if available, otherwise parent superview size
            // Note: .expansionContainerView() is optional - graceful fallback to fullViewSize
            let parentSize = containerGeometry.size != .zero ? containerGeometry.size : viewGeometry.fullViewSize
            size = CGSize(
                width: width ?? parentSize.width,
                height: height ?? parentSize.height
            )
            
        case .fullView:
            // .fullView means "expand to fill the container view"
            // REQUIRES .expansionContainerView() to define the container bounds
            if containerGeometry.size != .zero {
                // Use the explicitly defined container size
                size = containerGeometry.size
            } else {
                // If no container geometry yet, use the current view size as a reasonable default
                // This prevents expanding to full screen on first render
                size = viewGeometry.size
                
                #if DEBUG
                // Only warn if container has had a chance to render
                // (avoids false positive on first render cycle)
                if containerHasRendered {
                    FTLogger.warning("""
                        ExpansionTarget.fullView used without .expansionContainerView()!
                        
                        .fullView expects a container to be defined. Add .expansionContainerView() to your parent:
                        
                        YourContainer {
                            Content()
                                .expansionContainer(target: .fullView, ...)
                        }
                        .frame(width: 300, height: 300)
                        .expansionContainerView()  // ← Required for .fullView
                        
                        Using current view size as fallback.
                        """)
                }
                #endif
            }
            
        case .fullScreen:
            // Use full screen size (ignores safe area)
            size = viewGeometry.fullScreenSize
        }
        
        #if DEBUG
        // Assert only on truly invalid states that indicate bugs
        // (not on expected fallback scenarios)
        if size.width <= 0 || size.height <= 0 {
            assertionFailure("""
                getTargetSize: Calculated invalid size (\(size.width)×\(size.height)) for target \(target.displayName)
                
                This indicates a real bug. Check:
                - ScreenSizeProvider is wrapping your app root
                - Custom sizes have positive dimensions
                - View hierarchy is set up correctly
                """)
        }
        #endif
        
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
