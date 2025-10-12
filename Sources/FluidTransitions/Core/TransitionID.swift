import Foundation

/// A type-safe identifier for matched view transitions.
///
/// `TransitionID` provides compile-time safety for identifying views
/// that should animate together during transitions.
///
/// Example:
/// ```swift
/// extension TransitionID {
///     static let heroCard = TransitionID("hero-card")
/// }
///
/// // Usage
/// CardView()
///     .matchedTransition(id: .heroCard, in: namespace)
/// ```
public struct TransitionID: Hashable, Sendable {
    
    // MARK: - Properties
    
    private let value: String
    
    // MARK: - Initialization
    
    /// Creates a transition identifier with the specified string value.
    ///
    /// - Parameter value: A unique string identifier
    public init(_ value: String) {
        self.value = value
    }
    
    // MARK: - Hashable
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(value)
    }
    
    public static func == (lhs: TransitionID, rhs: TransitionID) -> Bool {
        lhs.value == rhs.value
    }
}

// MARK: - CustomStringConvertible

extension TransitionID: CustomStringConvertible {
    public var description: String {
        "TransitionID(\(value))"
    }
}

// MARK: - ExpressibleByStringLiteral

extension TransitionID: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(value)
    }
}

// MARK: - Common Identifiers

extension TransitionID {
    /// Identifier for card views
    public static let card = TransitionID("card")
    
    /// Identifier for image views
    public static let image = TransitionID("image")
    
    /// Identifier for avatar/profile pictures
    public static let avatar = TransitionID("avatar")
    
    /// Identifier for background views
    public static let background = TransitionID("background")
    
    /// Identifier for title/header text
    public static let title = TransitionID("title")
    
    /// Identifier for subtitle/secondary text
    public static let subtitle = TransitionID("subtitle")
    
    /// Identifier for button elements
    public static let button = TransitionID("button")
    
    /// Identifier for icon/symbol views
    public static let icon = TransitionID("icon")
    
    /// Identifier for badge/notification indicators
    public static let badge = TransitionID("badge")
    
    /// Identifier for container views
    public static let container = TransitionID("container")
    
    /// Identifier for overlay views
    public static let overlay = TransitionID("overlay")
    
    /// Identifier for modal/sheet presentations
    public static let modal = TransitionID("modal")
}

// MARK: - Factory Methods

extension TransitionID {
    /// Creates a transition ID for an indexed item.
    ///
    /// - Parameter index: The item index
    /// - Returns: A unique transition ID
    public static func item(_ index: Int) -> TransitionID {
        TransitionID("item-\(index)")
    }
    
    /// Creates a transition ID for an item with UUID.
    ///
    /// - Parameter id: The item's UUID
    /// - Returns: A unique transition ID
    public static func item(_ id: UUID) -> TransitionID {
        TransitionID("item-\(id.uuidString)")
    }
    
    /// Creates a prefixed transition ID.
    ///
    /// Useful for creating scoped identifiers within a feature or module.
    ///
    /// Example:
    /// ```swift
    /// let profileID = TransitionID.prefixed("profile", "avatar")
    /// // Results in: "profile-avatar"
    /// ```
    ///
    /// - Parameters:
    ///   - prefix: The prefix string
    ///   - identifier: The identifier to suffix
    /// - Returns: A prefixed transition ID
    public static func prefixed(_ prefix: String, _ identifier: String) -> TransitionID {
        TransitionID("\(prefix)-\(identifier)")
    }
    
    /// Creates a prefixed transition ID from another TransitionID.
    ///
    /// - Parameters:
    ///   - prefix: The prefix string
    ///   - identifier: The TransitionID to prefix
    /// - Returns: A prefixed transition ID
    public static func prefixed(_ prefix: String, _ identifier: TransitionID) -> TransitionID {
        TransitionID("\(prefix)-\(identifier.value)")
    }
}

