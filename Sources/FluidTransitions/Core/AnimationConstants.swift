import Foundation
import SwiftUI

// MARK: - Animation Constants

/// Constants for animation timing and behavior
public enum AnimationConstants {
    
    // MARK: - Duration
    
    /// Quick animation duration (in seconds)
    public static let quickDuration: TimeInterval = 0.2
    
    /// Standard animation duration (in seconds)
    public static let standardDuration: TimeInterval = 0.3
    
    /// Moderate animation duration (in seconds)
    public static let moderateDuration: TimeInterval = 0.4
    
    /// Extended animation duration (in seconds)
    public static let extendedDuration: TimeInterval = 0.5
    
    /// Dramatic animation duration (in seconds)
    public static let dramaticDuration: TimeInterval = 0.6
    
    // MARK: - Spring Response
    
    /// Quick spring response (in seconds)
    public static let quickSpringResponse: Double = 0.3
    
    /// Standard spring response (in seconds)
    public static let standardSpringResponse: Double = 0.5
    
    /// Extended spring response (in seconds)
    public static let extendedSpringResponse: Double = 0.6
    
    // MARK: - Damping
    
    /// High damping fraction (less bouncy)
    public static let highDamping: Double = 0.9
    
    /// Standard damping fraction (balanced)
    public static let standardDamping: Double = 0.8
    
    /// Medium damping fraction (moderate bounce)
    public static let mediumDamping: Double = 0.7
    
    /// Low damping fraction (more bounce)
    public static let lowDamping: Double = 0.55
    
    /// Custom damping for pop animations (bouncy balloon effect)
    public static let popDamping: Double = 0.4
    
    /// Spring response for bouncy pop animations (in seconds)
    public static let bouncySpringResponse: Double = 0.35
    
    // MARK: - Expansion-Specific Animations
    
    /// Animation for full screen expansion (smooth, cinematic, fluid)
    /// Uses longer response and lower damping for elegant full-screen transitions
    public static let fullScreenExpansion: Animation = .spring(
        response: 0.6,
        dampingFraction: 0.78
    )
    
    /// Animation for full view expansion (quick, responsive)
    public static let fullViewExpansion: Animation = .spring(
        response: 0.4,
        dampingFraction: 0.9
    )
    
    /// Animation for custom size expansion (balanced)
    public static let customExpansion: Animation = .spring(
        response: 0.45,
        dampingFraction: 0.85
    )
    
    /// Animation for flexible expansion (adaptive)
    public static let flexibleExpansion: Animation = .spring(
        response: 0.4,
        dampingFraction: 0.88
    )
}

