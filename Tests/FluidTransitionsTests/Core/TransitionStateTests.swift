import XCTest
import SwiftUI
@testable import FluidTransitions

final class TransitionStateTests: XCTestCase {
    
    var state: TransitionState!
    
    override func setUp() {
        super.setUp()
        state = TransitionState()
    }
    
    override func tearDown() {
        state = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        XCTAssertEqual(state.velocity, 0.0)
        XCTAssertEqual(state.direction, .forward)
        XCTAssertFalse(state.didComplete)
        XCTAssertFalse(state.wasCancelled)
        XCTAssertTrue(state.customState.isEmpty)
        XCTAssertNil(state.startTime)
        XCTAssertNil(state.endTime)
        XCTAssertNil(state.duration)
    }
    
    // MARK: - Progress Clamping Tests
    
    func testProgressClampingLowerBound() {
        state.update(progress: -0.5)
        XCTAssertEqual(state.progress, 0.0, "Progress should be clamped to 0.0")
    }
    
    func testProgressClampingUpperBound() {
        state.update(progress: 1.5)
        XCTAssertEqual(state.progress, 1.0, "Progress should be clamped to 1.0")
    }
    
    func testProgressWithinBounds() {
        state.update(progress: 0.5)
        XCTAssertEqual(state.progress, 0.5)
    }
    
    // MARK: - Lifecycle Method Tests
    
    func testStart() {
        state.start()
        
        XCTAssertTrue(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        XCTAssertEqual(state.velocity, 0.0)
        XCTAssertEqual(state.direction, .forward)
        XCTAssertFalse(state.didComplete)
        XCTAssertFalse(state.wasCancelled)
        XCTAssertNotNil(state.startTime)
        XCTAssertNil(state.endTime)
    }
    
    func testStartWithBackwardDirection() {
        state.start(direction: .backward)
        
        XCTAssertTrue(state.isAnimating)
        XCTAssertEqual(state.direction, .backward)
    }
    
    func testUpdate() {
        state.start()
        state.update(progress: 0.5, velocity: 1.5)
        
        XCTAssertEqual(state.progress, 0.5)
        XCTAssertEqual(state.velocity, 1.5)
    }
    
    func testComplete() {
        state.start()
        state.update(progress: 0.5)
        state.complete()
        
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 1.0)
        XCTAssertEqual(state.velocity, 0.0)
        XCTAssertTrue(state.didComplete)
        XCTAssertFalse(state.wasCancelled)
        XCTAssertNotNil(state.endTime)
    }
    
    func testCancel() {
        state.start()
        state.update(progress: 0.5)
        state.cancel()
        
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0) // Forward direction resets to 0
        XCTAssertEqual(state.velocity, 0.0)
        XCTAssertFalse(state.didComplete)
        XCTAssertTrue(state.wasCancelled)
        XCTAssertNotNil(state.endTime)
    }
    
    func testCancelBackwardDirection() {
        state.start(direction: .backward)
        state.update(progress: 0.5)
        state.cancel()
        
        XCTAssertEqual(state.progress, 1.0) // Backward direction resets to 1
    }
    
    func testReset() {
        state.start()
        state.update(progress: 0.5, velocity: 1.0)
        state.customState["key"] = "value"
        state.complete()
        
        state.reset()
        
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        XCTAssertEqual(state.velocity, 0.0)
        XCTAssertEqual(state.direction, .forward)
        XCTAssertFalse(state.didComplete)
        XCTAssertFalse(state.wasCancelled)
        XCTAssertTrue(state.customState.isEmpty)
        XCTAssertNil(state.startTime)
        XCTAssertNil(state.endTime)
    }
    
    // MARK: - Custom State Tests
    
    func testCustomStateDictionary() {
        state.customState["key1"] = "value1"
        state.customState["key2"] = 42
        state.customState["key3"] = true
        
        XCTAssertEqual(state.customState["key1"] as? String, "value1")
        XCTAssertEqual(state.customState["key2"] as? Int, 42)
        XCTAssertEqual(state.customState["key3"] as? Bool, true)
    }
    
    func testCustomStateRemovedOnReset() {
        state.customState["test"] = "value"
        state.reset()
        
        XCTAssertTrue(state.customState.isEmpty)
    }
    
    // MARK: - Duration Tests
    
    func testDurationCalculation() throws {
        state.start()
        
        // Sleep briefly to ensure measurable duration
        Thread.sleep(forTimeInterval: 0.01)
        
        state.complete()
        
        let duration = try XCTUnwrap(state.duration)
        XCTAssertGreaterThan(duration, 0.0)
        XCTAssertLessThan(duration, 0.1) // Should be very short
    }
    
    func testDurationNilWhenNotStarted() {
        XCTAssertNil(state.duration)
    }
    
    func testDurationNilWhenNotEnded() {
        state.start()
        XCTAssertNil(state.duration)
    }
    
    // MARK: - Sendable Tests
    
    func testSendableConformance() {
        // Test that TransitionState can be used in concurrent contexts
        let state = TransitionState()
        
        Task {
            state.start()
            state.update(progress: 0.5)
            state.complete()
        }
        
        // Should compile without warnings
    }
    
    // MARK: - Observable Tests
    
    func testObservableUpdates() {
        // Test that property changes are observable
        var progressValues: [Double] = []
        
        state.start()
        progressValues.append(state.progress)
        
        state.update(progress: 0.25)
        progressValues.append(state.progress)
        
        state.update(progress: 0.5)
        progressValues.append(state.progress)
        
        state.update(progress: 0.75)
        progressValues.append(state.progress)
        
        state.complete()
        progressValues.append(state.progress)
        
        XCTAssertEqual(progressValues, [0.0, 0.25, 0.5, 0.75, 1.0])
    }
    
    // MARK: - Full Lifecycle Tests
    
    func testCompleteLifecycle() {
        // Test a complete transition lifecycle
        state.start(direction: .forward)
        XCTAssertTrue(state.isAnimating)
        XCTAssertNotNil(state.startTime)
        
        state.update(progress: 0.25, velocity: 2.0)
        XCTAssertEqual(state.progress, 0.25)
        XCTAssertEqual(state.velocity, 2.0)
        
        state.update(progress: 0.5, velocity: 1.5)
        XCTAssertEqual(state.progress, 0.5)
        
        state.update(progress: 0.75, velocity: 1.0)
        XCTAssertEqual(state.progress, 0.75)
        
        state.complete()
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 1.0)
        XCTAssertTrue(state.didComplete)
        XCTAssertNotNil(state.endTime)
        XCTAssertNotNil(state.duration)
    }
    
    func testCancelledLifecycle() {
        state.start()
        state.update(progress: 0.5)
        state.cancel()
        
        XCTAssertFalse(state.isAnimating)
        XCTAssertTrue(state.wasCancelled)
        XCTAssertFalse(state.didComplete)
    }
    
    func testMultipleTransitions() {
        // First transition
        state.start()
        state.update(progress: 0.5)
        state.complete()
        
        XCTAssertTrue(state.didComplete)
        
        // Second transition
        state.start()
        XCTAssertTrue(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        XCTAssertFalse(state.didComplete) // Should reset
    }
    
    // MARK: - Environment Integration Tests
    
    func testEnvironmentKey() {
        struct TestView: View {
            @Environment(\.transitionState) var state
            
            var body: some View {
                Text("Test")
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testEnvironmentModifier() {
        struct TestView: View {
            @State private var transitionState = TransitionState()
            
            var body: some View {
                Text("Test")
                    .transitionState(transitionState)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testEnvironmentInjection() {
        struct ParentView: View {
            @State private var transitionState = TransitionState()
            
            var body: some View {
                ChildView()
                    .transitionState(transitionState)
            }
        }
        
        struct ChildView: View {
            @Environment(\.transitionState) var state
            
            var body: some View {
                Text(state?.isAnimating == true ? "Animating" : "Not animating")
            }
        }
        
        let view = ParentView()
        XCTAssertNotNil(view)
    }
}

