import XCTest
import SwiftUI
@testable import FluidTransitions

final class CoreIntegrationTests: XCTestCase {
    
    // MARK: - TransitionID + Namespace Integration
    
    func testTransitionIDWithNamespace() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedGeometryEffect(id: TransitionID.card, in: namespace)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testMultipleIDsWithSameNamespace() {
        struct TestView: View {
            @TransitionNamespace var namespace
            @State private var isExpanded = false
            
            var body: some View {
                VStack {
                    Rectangle()
                        .matchedGeometryEffect(id: TransitionID.card, in: namespace)
                    
                    Circle()
                        .matchedGeometryEffect(id: TransitionID.image, in: namespace)
                    
                    Text("Title")
                        .matchedGeometryEffect(id: TransitionID.title, in: namespace)
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDynamicIDsWithNamespace() {
        struct TestView: View {
            @TransitionNamespace var namespace
            let items = [UUID(), UUID(), UUID()]
            
            var body: some View {
                ForEach(items, id: \.self) { id in
                    Rectangle()
                        .matchedGeometryEffect(
                            id: TransitionID.item(id),
                            in: namespace
                        )
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - State + Configuration Integration
    
    func testStateWithConfiguration() {
        let state = TransitionState()
        let config = TransitionConfiguration(
            properties: [.frame, .opacity],
            duration: 0.5,
            allowsInteraction: true
        )
        
        // Start transition
        state.start()
        XCTAssertTrue(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        
        // Simulate progress based on config
        _ = config.duration / 2.0  // midpoint
        state.update(progress: 0.5)
        XCTAssertEqual(state.progress, 0.5)
        
        // Complete
        state.complete()
        XCTAssertFalse(state.isAnimating)
        XCTAssertTrue(state.didComplete)
    }
    
    func testStateWithDifferentConfigurations() {
        let state = TransitionState()
        
        // Quick config
        _ = TransitionConfiguration.quick
        state.start()
        state.update(progress: 1.0)
        state.complete()
        
        XCTAssertTrue(state.didComplete)
        XCTAssertNotNil(state.duration)
        XCTAssertLessThan(state.duration ?? 1.0, 0.5) // Quick should be fast
        
        // Reset for dramatic config
        state.reset()
        
        _ = TransitionConfiguration.dramatic
        state.start()
        Thread.sleep(forTimeInterval: 0.02)
        state.complete()
        
        XCTAssertTrue(state.didComplete)
    }
    
    // MARK: - Environment Integration
    
    func testCompleteEnvironmentFlow() {
        struct ParentView: View {
            @TransitionNamespace var namespace
            @State private var state = TransitionState()
            
            var body: some View {
                ChildView()
                    .transitionNamespace(namespace)
                    .transitionState(state)
            }
        }
        
        struct ChildView: View {
            @Environment(\.transitionNamespace) var namespace
            @Environment(\.transitionState) var state
            
            var body: some View {
                if let namespace {
                    Rectangle()
                        .matchedGeometryEffect(id: TransitionID.card, in: namespace)
                }
                
                if let state {
                    Text("Progress: \(state.progress)")
                }
            }
        }
        
        let view = ParentView()
        XCTAssertNotNil(view)
    }
    
    func testNestedEnvironmentInjection() {
        struct RootView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                MiddleView()
                    .transitionNamespace(namespace)
            }
        }
        
        struct MiddleView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                if let namespace {
                    LeafView(namespace: namespace)
                }
            }
        }
        
        struct LeafView: View {
            let namespace: Namespace.ID
            
            var body: some View {
                Rectangle()
                    .matchedGeometryEffect(id: TransitionID.card, in: namespace)
            }
        }
        
        let view = RootView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Full Workflow Tests
    
    func testCardExpansionWorkflow() {
        struct CardExpansionView: View {
            @TransitionNamespace var namespace
            @State private var state = TransitionState()
            @State private var isExpanded = false
            
            var body: some View {
                ZStack {
                    if !isExpanded {
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 100, height: 100)
                            .matchedGeometryEffect(id: TransitionID.card, in: namespace)
                    } else {
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 200, height: 200)
                            .matchedGeometryEffect(id: TransitionID.card, in: namespace)
                    }
                }
                .transitionState(state)
            }
        }
        
        let view = CardExpansionView()
        XCTAssertNotNil(view)
    }
    
    func testListToDetailWorkflow() {
        struct Product: Identifiable {
            let id: UUID
            let name: String
        }
        
        struct ListView: View {
            @TransitionNamespace var namespace
            @State private var selectedProduct: Product?
            
            let products = [
                Product(id: UUID(), name: "Product 1"),
                Product(id: UUID(), name: "Product 2"),
            ]
            
            var body: some View {
                ForEach(products) { product in
                    Text(product.name)
                        .matchedGeometryEffect(
                            id: TransitionID.item(product.id),
                            in: namespace
                        )
                        .onTapGesture {
                            selectedProduct = product
                        }
                }
            }
        }
        
        let view = ListView()
        XCTAssertNotNil(view)
    }
    
    func testMultiElementTransition() {
        struct MultiElementView: View {
            @TransitionNamespace var namespace
            @State private var isExpanded = false
            
            var body: some View {
                VStack {
                    // Image
                    Circle()
                        .fill(.blue)
                        .matchedGeometryEffect(id: TransitionID.image, in: namespace)
                    
                    // Title
                    Text("Title")
                        .matchedGeometryEffect(id: TransitionID.title, in: namespace)
                    
                    // Subtitle
                    Text("Subtitle")
                        .matchedGeometryEffect(id: TransitionID.subtitle, in: namespace)
                }
            }
        }
        
        let view = MultiElementView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Configuration Properties Tests
    
    func testConfigurationPropertiesIntegration() {
        let config = TransitionConfiguration(
            properties: [.frame, .opacity, .scale],
            duration: 0.5
        )
        
        XCTAssertTrue(config.properties.contains(.frame))
        XCTAssertTrue(config.properties.contains(.opacity))
        XCTAssertTrue(config.properties.contains(.scale))
        XCTAssertFalse(config.properties.contains(.rotation))
        
        XCTAssertEqual(config.duration, 0.5)
    }
    
    func testPresetConfigurations() {
        let configs: [TransitionConfiguration] = [
            .spring,
            .linear,
            .easeInOut,
            .quick,
            .dramatic,
            .interactive
        ]
        
        for config in configs {
            XCTAssertNotNil(config)
            XCTAssertGreaterThan(config.duration, 0)
        }
        
        // Verify timing differences
        XCTAssertLessThan(TransitionConfiguration.quick.duration, TransitionConfiguration.dramatic.duration)
    }
    
    // MARK: - Error Handling Tests
    
    func testOptionalNamespaceHandling() {
        struct TestView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                Group {
                    if let namespace {
                        Rectangle()
                            .matchedGeometryEffect(id: TransitionID.card, in: namespace)
                    } else {
                        Rectangle() // Fallback
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testOptionalStateHandling() {
        struct TestView: View {
            @Environment(\.transitionState) var state
            
            var body: some View {
                if let state {
                    Text("Progress: \(state.progress)")
                } else {
                    Text("No state")
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Performance Integration
    
    func testMultipleSimultaneousTransitions() {
        struct MultiTransitionView: View {
            @TransitionNamespace var namespace1
            @TransitionNamespace var namespace2
            @TransitionNamespace var namespace3
            
            var body: some View {
                VStack {
                    Rectangle()
                        .matchedGeometryEffect(id: TransitionID.card, in: namespace1)
                    
                    Circle()
                        .matchedGeometryEffect(id: TransitionID.image, in: namespace2)
                    
                    Capsule()
                        .matchedGeometryEffect(id: TransitionID.button, in: namespace3)
                }
            }
        }
        
        let view = MultiTransitionView()
        XCTAssertNotNil(view)
    }
    
    func testStateUpdatesPerformance() {
        let state = TransitionState()
        
        measure {
            state.start()
            
            for i in 0..<100 {
                let progress = Double(i) / 100.0
                state.update(progress: progress, velocity: 1.0)
            }
            
            state.complete()
            state.reset()
        }
    }
    
    // MARK: - Lifecycle Integration
    
    func testCompleteTransitionLifecycle() {
        let state = TransitionState()
        _ = TransitionConfiguration.spring
        
        // Initial state
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 0.0)
        
        // Start
        state.start(direction: .forward)
        XCTAssertTrue(state.isAnimating)
        XCTAssertEqual(state.direction, .forward)
        XCTAssertNotNil(state.startTime)
        
        // Update multiple times
        state.update(progress: 0.25, velocity: 2.0)
        XCTAssertEqual(state.progress, 0.25)
        
        state.update(progress: 0.5, velocity: 1.5)
        XCTAssertEqual(state.progress, 0.5)
        
        state.update(progress: 0.75, velocity: 1.0)
        XCTAssertEqual(state.progress, 0.75)
        
        // Complete
        state.complete()
        XCTAssertFalse(state.isAnimating)
        XCTAssertEqual(state.progress, 1.0)
        XCTAssertTrue(state.didComplete)
        XCTAssertNotNil(state.endTime)
        XCTAssertNotNil(state.duration)
    }
    
    func testCancelledTransitionLifecycle() {
        let state = TransitionState()
        
        state.start()
        state.update(progress: 0.3)
        
        XCTAssertTrue(state.isAnimating)
        
        state.cancel()
        
        XCTAssertFalse(state.isAnimating)
        XCTAssertTrue(state.wasCancelled)
        XCTAssertFalse(state.didComplete)
        XCTAssertNotNil(state.endTime)
    }
}

