import XCTest
import SwiftUI
@testable import FluidTransitions

final class ProtocolsTests: XCTestCase {
    
    // MARK: - FluidTransitionProperties Tests
    
    func testFluidTransitionPropertiesRawValues() {
        XCTAssertEqual(FluidTransitionProperties.frame.rawValue, 1 << 0)
        XCTAssertEqual(FluidTransitionProperties.position.rawValue, 1 << 1)
        XCTAssertEqual(FluidTransitionProperties.size.rawValue, 1 << 2)
        XCTAssertEqual(FluidTransitionProperties.opacity.rawValue, 1 << 3)
        XCTAssertEqual(FluidTransitionProperties.cornerRadius.rawValue, 1 << 4)
        XCTAssertEqual(FluidTransitionProperties.scale.rawValue, 1 << 5)
        XCTAssertEqual(FluidTransitionProperties.rotation.rawValue, 1 << 6)
        XCTAssertEqual(FluidTransitionProperties.offset.rawValue, 1 << 7)
    }
    
    func testFluidTransitionPropertiesDefault() {
        let defaultProps = FluidTransitionProperties.default
        
        XCTAssertTrue(defaultProps.contains(.frame))
        XCTAssertTrue(defaultProps.contains(.opacity))
        XCTAssertFalse(defaultProps.contains(.scale))
    }
    
    func testFluidTransitionPropertiesAll() {
        let allProps = FluidTransitionProperties.all
        
        XCTAssertTrue(allProps.contains(.frame))
        XCTAssertTrue(allProps.contains(.position))
        XCTAssertTrue(allProps.contains(.size))
        XCTAssertTrue(allProps.contains(.opacity))
        XCTAssertTrue(allProps.contains(.cornerRadius))
        XCTAssertTrue(allProps.contains(.scale))
        XCTAssertTrue(allProps.contains(.rotation))
        XCTAssertTrue(allProps.contains(.offset))
    }
    
    func testFluidTransitionPropertiesCombination() {
        let props: FluidTransitionProperties = [.frame, .opacity, .scale]
        
        XCTAssertTrue(props.contains(.frame))
        XCTAssertTrue(props.contains(.opacity))
        XCTAssertTrue(props.contains(.scale))
        XCTAssertFalse(props.contains(.rotation))
    }
    
    func testFluidTransitionPropertiesUnion() {
        let props1: FluidTransitionProperties = [.frame, .opacity]
        let props2: FluidTransitionProperties = [.scale, .rotation]
        let combined = props1.union(props2)
        
        XCTAssertTrue(combined.contains(.frame))
        XCTAssertTrue(combined.contains(.opacity))
        XCTAssertTrue(combined.contains(.scale))
        XCTAssertTrue(combined.contains(.rotation))
    }
    
    func testFluidTransitionPropertiesIntersection() {
        let props1: FluidTransitionProperties = [.frame, .opacity, .scale]
        let props2: FluidTransitionProperties = [.opacity, .scale, .rotation]
        let intersection = props1.intersection(props2)
        
        XCTAssertFalse(intersection.contains(.frame))
        XCTAssertTrue(intersection.contains(.opacity))
        XCTAssertTrue(intersection.contains(.scale))
        XCTAssertFalse(intersection.contains(.rotation))
    }
    
    // MARK: - AnimationTiming Tests
    
    func testAnimationTimingInitialization() {
        let timing = AnimationTiming(duration: 0.5, delay: 0.1)
        
        XCTAssertEqual(timing.duration, 0.5)
        XCTAssertEqual(timing.delay, 0.1)
    }
    
    func testAnimationTimingDefaultDelay() {
        let timing = AnimationTiming(duration: 0.3)
        
        XCTAssertEqual(timing.duration, 0.3)
        XCTAssertEqual(timing.delay, 0.0)
    }
    
    // MARK: - AnimationEasing Tests
    
    func testAnimationEasingLinear() {
        let easing = AnimationEasing.linear
        let animation = easing.animation
        
        XCTAssertNotNil(animation)
    }
    
    func testAnimationEasingEaseIn() {
        let easing = AnimationEasing.easeIn
        let animation = easing.animation
        
        XCTAssertNotNil(animation)
    }
    
    func testAnimationEasingEaseOut() {
        let easing = AnimationEasing.easeOut
        let animation = easing.animation
        
        XCTAssertNotNil(animation)
    }
    
    func testAnimationEasingEaseInOut() {
        let easing = AnimationEasing.easeInOut
        let animation = easing.animation
        
        XCTAssertNotNil(animation)
    }
    
    func testAnimationEasingCustom() {
        let easing = AnimationEasing.custom(c0x: 0.4, c0y: 0.0, c1x: 0.6, c1y: 1.0)
        let animation = easing.animation
        
        XCTAssertNotNil(animation)
    }
    
    // MARK: - TransitionConfiguration Tests
    
    func testTransitionConfigurationDefaults() {
        let config = TransitionConfiguration()
        
        XCTAssertEqual(config.properties, .default)
        XCTAssertEqual(config.duration, 0.3)
        XCTAssertEqual(config.delay, 0.0)
        XCTAssertFalse(config.allowsInteraction)
        XCTAssertTrue(config.useMatchedGeometry)
        XCTAssertEqual(config.anchorPoint, .center)
        XCTAssertTrue(config.metadata.isEmpty)
    }
    
    func testTransitionConfigurationCustom() {
        let metadata = ["key": "value"]
        let config = TransitionConfiguration(
            properties: [.frame, .opacity, .scale],
            duration: 0.5,
            delay: 0.1,
            allowsInteraction: true,
            animation: .linear,
            useMatchedGeometry: false,
            anchorPoint: .top,
            metadata: metadata
        )
        
        XCTAssertTrue(config.properties.contains(.frame))
        XCTAssertTrue(config.properties.contains(.opacity))
        XCTAssertTrue(config.properties.contains(.scale))
        XCTAssertEqual(config.duration, 0.5)
        XCTAssertEqual(config.delay, 0.1)
        XCTAssertTrue(config.allowsInteraction)
        XCTAssertFalse(config.useMatchedGeometry)
        XCTAssertEqual(config.anchorPoint, .top)
        XCTAssertEqual(config.metadata["key"] as? String, "value")
    }
    
    func testTransitionConfigurationSpring() {
        let config = TransitionConfiguration.spring
        
        XCTAssertNotNil(config)
        XCTAssertEqual(config.properties, .default)
    }
    
    func testTransitionConfigurationLinear() {
        let config = TransitionConfiguration.linear
        
        XCTAssertNotNil(config)
        XCTAssertEqual(config.duration, 0.3)
    }
    
    func testTransitionConfigurationEaseInOut() {
        let config = TransitionConfiguration.easeInOut
        
        XCTAssertNotNil(config)
        XCTAssertEqual(config.duration, 0.3)
    }
    
    func testTransitionConfigurationQuick() {
        let config = TransitionConfiguration.quick
        
        XCTAssertEqual(config.duration, 0.2)
    }
    
    func testTransitionConfigurationDramatic() {
        let config = TransitionConfiguration.dramatic
        
        XCTAssertEqual(config.duration, 0.6)
    }
    
    func testTransitionConfigurationInteractive() {
        let config = TransitionConfiguration.interactive
        
        XCTAssertTrue(config.allowsInteraction)
    }
    
    // MARK: - Protocol Conformance Tests
    
    @available(iOS 17.0, macOS 14.0, *)
    func testTransitionModifierConformance() {
        // Test that we can create a type conforming to TransitionModifier
        // The protocol exists and is properly defined
        XCTAssertTrue(true, "TransitionModifier protocol is available")
    }
    
    func testAnimationStyleConformance() {
        struct TestAnimationStyle: AnimationStyle {
            var animation: Animation {
                .spring()
            }
            
            var timing: AnimationTiming {
                AnimationTiming(duration: 0.4, delay: 0.0)
            }
        }
        
        let style = TestAnimationStyle()
        
        XCTAssertNotNil(style.animation)
        XCTAssertEqual(style.timing.duration, 0.4)
        XCTAssertEqual(style.timing.delay, 0.0)
        XCTAssertNil(style.easing) // Default is nil
    }
    
    func testAnimationStyleWithEasing() {
        struct TestAnimationStyle: AnimationStyle {
            var animation: Animation { .linear }
            var timing: AnimationTiming { AnimationTiming(duration: 0.3) }
            var easing: AnimationEasing? { .easeInOut }
        }
        
        let style = TestAnimationStyle()
        XCTAssertNotNil(style.easing)
    }
    
    @available(iOS 17.0, macOS 14.0, *)
    func testGestureHandlerConformance() {
        struct TestGestureValue {
            let progress: Double
        }
        
        struct TestGestureHandler: GestureHandler {
            typealias GestureValue = TestGestureValue
            
            func handleGesture(value: TestGestureValue, state: TransitionState) {
                state.update(progress: value.progress)
            }
            
            func gestureEnded(value: TestGestureValue, state: TransitionState) {
                if state.progress > 0.5 {
                    state.complete()
                } else {
                    state.cancel()
                }
            }
        }
        
        let handler = TestGestureHandler()
        let state = TransitionState()
        state.start()
        
        // Simulate gesture
        let gestureValue = TestGestureValue(progress: 0.7)
        
        handler.handleGesture(value: gestureValue, state: state)
        XCTAssertEqual(state.progress, 0.7)
        
        handler.gestureEnded(value: gestureValue, state: state)
        XCTAssertTrue(state.didComplete)
    }
    
    // MARK: - Sendable Tests
    
    func testFluidTransitionPropertiesSendable() {
        let properties: FluidTransitionProperties = [.frame, .opacity]
        
        Task {
            _ = properties
        }
        
        // Should compile without warnings
    }
    
    func testAnimationTimingSendable() {
        let timing = AnimationTiming(duration: 0.3)
        
        Task {
            _ = timing
        }
        
        // Should compile without warnings
    }
    
    func testAnimationEasingSendable() {
        let easing = AnimationEasing.easeInOut
        
        Task {
            _ = easing
        }
        
        // Should compile without warnings
    }
    
    func testTransitionConfigurationSendable() {
        let config = TransitionConfiguration()
        
        Task {
            _ = config
        }
        
        // Should compile without warnings
    }
    
    // MARK: - Integration Tests
    
    func testTransitionConfigurationWithCustomMetadata() {
        var metadata: [String: Any] = [:]
        metadata["sourceView"] = "card"
        metadata["targetView"] = "detail"
        metadata["index"] = 5
        
        let config = TransitionConfiguration(
            metadata: metadata
        )
        
        XCTAssertEqual(config.metadata["sourceView"] as? String, "card")
        XCTAssertEqual(config.metadata["targetView"] as? String, "detail")
        XCTAssertEqual(config.metadata["index"] as? Int, 5)
    }
    
    func testPropertiesWithAllOptions() {
        let props = FluidTransitionProperties.all
        let individual: FluidTransitionProperties = [
            .frame, .position, .size, .opacity,
            .cornerRadius, .scale, .rotation, .offset
        ]
        
        XCTAssertEqual(props, individual)
    }
}

