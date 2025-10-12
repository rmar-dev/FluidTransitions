import SwiftUI

// MARK: - MatchedTransitionModifier

/// A view modifier that applies matched geometry effect with FluidTransitions properties.
///
/// This modifier converts FluidTransitions' `FluidTransitionProperties` to SwiftUI's
/// native `MatchedGeometryProperties` and applies the matched geometry effect.
///
/// You typically don't use this directly - use `.matchedTransition()` instead.
struct MatchedTransitionModifier: ViewModifier {
    let id: TransitionID
    let namespace: Namespace.ID
    let properties: FluidTransitionProperties
    let anchor: UnitPoint
    let isSource: Bool
    
    func body(content: Content) -> some View {
        content
            .matchedGeometryEffect(
                id: id,
                in: namespace,
                properties: convertProperties(properties),
                anchor: anchor,
                isSource: isSource
            )
    }
    
    /// Converts FluidTransitionProperties to SwiftUI's MatchedGeometryProperties.
    ///
    /// - Parameter props: The FluidTransitionProperties to convert
    /// - Returns: The equivalent MatchedGeometryProperties
    private func convertProperties(_ props: FluidTransitionProperties) -> MatchedGeometryProperties {
        var result: MatchedGeometryProperties = []
        
        // Frame includes both position and size
        if props.contains(.frame) {
            result.insert(.frame)
        }
        
        // Position can be specified separately
        if props.contains(.position) {
            result.insert(.position)
        }
        
        // Size can be specified separately
        if props.contains(.size) {
            result.insert(.size)
        }
        
        // Note: SwiftUI's matchedGeometryEffect only supports frame, position, and size.
        // Other properties like opacity, cornerRadius, etc. would need to be handled
        // through additional view modifiers or custom implementations.
        
        // If no properties are specified, default to frame
        if result.isEmpty {
            result.insert(.frame)
        }
        
        return result
    }
}


