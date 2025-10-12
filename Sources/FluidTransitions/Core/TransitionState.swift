import Foundation
import Observation

/// Observable state object for tracking and managing transition progress.
///
/// `TransitionState` provides real-time updates about transition progress,
/// velocity, and lifecycle events. Use it to coordinate animations or
/// respond to transition state changes.
///
/// Example:
/// ```swift
/// struct ContentView: View {
///     @State private var transitionState = TransitionState()
///
///     var body: some View {
///         VStack {
///             Text("Progress: \(transitionState.progress)")
///             Text("Velocity: \(transitionState.velocity)")
///         }
///         .transitionState(transitionState)
///     }
/// }
/// ```
@available(iOS 17.0, macOS 14.0, *)
@Observable
public final class TransitionState: @unchecked Sendable {
    
    // MARK: - Types
    
    /// The direction of a transition.
    public enum Direction: Sendable {
        /// Transition is moving forward (e.g., presenting)
        case forward
        /// Transition is moving backward (e.g., dismissing)
        case backward
    }
    
    // MARK: - Properties
    
    /// Whether a transition is currently animating.
    public private(set) var isAnimating: Bool = false
    
    /// The current progress of the transition (0.0 to 1.0).
    ///
    /// This value is automatically clamped to the 0.0...1.0 range.
    public private(set) var progress: Double = 0.0 {
        didSet {
            progress = min(max(progress, 0.0), 1.0)
        }
    }
    
    /// The current velocity of the transition.
    ///
    /// Positive values indicate forward movement, negative values indicate backward movement.
    public private(set) var velocity: Double = 0.0
    
    /// The direction of the current transition.
    public private(set) var direction: Direction = .forward
    
    /// Whether the transition completed successfully.
    public private(set) var didComplete: Bool = false
    
    /// Whether the transition was cancelled.
    public private(set) var wasCancelled: Bool = false
    
    /// Custom state dictionary for storing additional data.
    ///
    /// Use this to attach custom metadata to the transition state.
    ///
    /// Example:
    /// ```swift
    /// transitionState.customState["sourceView"] = viewID
    /// transitionState.customState["animationCurve"] = "spring"
    /// ```
    public var customState: [String: Any] = [:]
    
    /// The timestamp when the transition started.
    public private(set) var startTime: Date?
    
    /// The timestamp when the transition ended.
    public private(set) var endTime: Date?
    
    /// The duration of the transition (calculated from start to end).
    public var duration: TimeInterval? {
        guard let startTime, let endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
    
    // MARK: - Initialization
    
    /// Creates a new transition state.
    public init() {}
    
    // MARK: - Lifecycle Methods
    
    /// Starts the transition.
    ///
    /// - Parameter direction: The direction of the transition (default: `.forward`)
    public func start(direction: Direction = .forward) {
        isAnimating = true
        progress = 0.0
        velocity = 0.0
        self.direction = direction
        didComplete = false
        wasCancelled = false
        startTime = Date()
        endTime = nil
    }
    
    /// Updates the transition progress and velocity.
    ///
    /// Progress is automatically clamped to 0.0...1.0.
    ///
    /// - Parameters:
    ///   - progress: The new progress value
    ///   - velocity: The current velocity (default: 0.0)
    public func update(progress: Double, velocity: Double = 0.0) {
        self.progress = progress
        self.velocity = velocity
    }
    
    /// Completes the transition successfully.
    ///
    /// Sets `isAnimating` to false, `progress` to 1.0, and `didComplete` to true.
    public func complete() {
        isAnimating = false
        progress = 1.0
        velocity = 0.0
        didComplete = true
        wasCancelled = false
        endTime = Date()
    }
    
    /// Cancels the transition.
    ///
    /// Sets `isAnimating` to false and `wasCancelled` to true.
    /// Progress is reset to the direction-appropriate value (0.0 for forward, 1.0 for backward).
    public func cancel() {
        isAnimating = false
        progress = direction == .forward ? 0.0 : 1.0
        velocity = 0.0
        didComplete = false
        wasCancelled = true
        endTime = Date()
    }
    
    /// Resets the transition state to initial values.
    ///
    /// Clears all state including custom state dictionary.
    public func reset() {
        isAnimating = false
        progress = 0.0
        velocity = 0.0
        direction = .forward
        didComplete = false
        wasCancelled = false
        customState.removeAll()
        startTime = nil
        endTime = nil
    }
}

// MARK: - Environment Support

import SwiftUI

/// Environment key for injecting a transition state.
@available(iOS 17.0, macOS 14.0, *)
private struct TransitionStateKey: EnvironmentKey {
    static let defaultValue: TransitionState? = nil
}

@available(iOS 17.0, macOS 14.0, *)
extension EnvironmentValues {
    /// The current transition state from the environment.
    ///
    /// Use this to access a transition state that was injected via `.transitionState(_:)`.
    public var transitionState: TransitionState? {
        get { self[TransitionStateKey.self] }
        set { self[TransitionStateKey.self] = newValue }
    }
}

@available(iOS 17.0, macOS 14.0, *)
extension View {
    /// Injects a transition state into the environment.
    ///
    /// Child views can access the state via `@Environment(\.transitionState)`.
    ///
    /// Example:
    /// ```swift
    /// struct ParentView: View {
    ///     @State private var transitionState = TransitionState()
    ///
    ///     var body: some View {
    ///         ChildView()
    ///             .transitionState(transitionState)
    ///     }
    /// }
    ///
    /// struct ChildView: View {
    ///     @Environment(\.transitionState) var state
    ///
    ///     var body: some View {
    ///         if let state {
    ///             Text("Progress: \(state.progress)")
    ///         }
    ///     }
    /// }
    /// ```
    ///
    /// - Parameter state: The transition state to inject
    /// - Returns: A view with the state in its environment
    public func transitionState(_ state: TransitionState) -> some View {
        environment(\.transitionState, state)
    }
}

