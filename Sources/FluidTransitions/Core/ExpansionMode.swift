import Foundation

// MARK: - Expansion Mode

/// Defines how a view expands during a transition.
///
/// Use this to control whether an expanding view pushes other content around
/// or overlays on top of the existing content.
///
/// Example:
/// ```swift
/// .matchedTransition(id: .card, in: namespace, expansionMode: .overlay)
/// ```
public enum ExpansionMode: Sendable {
    /// The view expands within the layout, pushing other content around.
    ///
    /// This is the default mode where the view is part of the layout hierarchy
    /// and its size changes affect the surrounding views.
    case pushContent
    
    /// The view expands as an overlay on top of other content.
    ///
    /// In this mode, the view is rendered in a ZStack overlay and doesn't
    /// affect the layout of surrounding views. Often combined with a dimmed
    /// background for focus.
    case overlay
}


