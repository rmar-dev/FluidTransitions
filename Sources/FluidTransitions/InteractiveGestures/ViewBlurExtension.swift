import SwiftUI

// MARK: - View Blur Extension

public extension View {
    /// Marks a view to be excluded from blur during gestures
    func excludeFromGestureBlur(identifier: String) -> some View {
        self.accessibilityIdentifier(IdentifierConstants.gestureExcludeIdentifier(identifier))
    }
}


