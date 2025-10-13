import Foundation

// MARK: - Identifier Constants

/// Constants for view identifiers and accessibility
public enum IdentifierConstants {
    
    // MARK: - View Identifiers
    
    /// Identifier for the settings button to exclude from blur
    public static let settingsButton = "settings-button"
    
    /// Identifier for the back button to exclude from blur
    public static let backButton = "back-button"
    
    /// Prefix for views excluded from gesture blur effects
    public static let gestureExcludePrefix = "gesture-exclude-"
    
    // MARK: - Logger
    
    /// Subsystem identifier for logging
    public static let loggerSubsystem = "com.fluidtransitions"
    
    /// Category identifier for logging
    public static let loggerCategory = "FluidTransitions"
    
    // MARK: - Helper Methods
    
    /// Creates a gesture exclude identifier
    /// - Parameter identifier: The base identifier
    /// - Returns: A formatted exclude identifier
    public static func gestureExcludeIdentifier(_ identifier: String) -> String {
        return "\(gestureExcludePrefix)\(identifier)"
    }
}


