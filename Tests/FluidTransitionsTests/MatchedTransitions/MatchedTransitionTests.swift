import XCTest
import SwiftUI
@testable import FluidTransitions

/// Unit tests for the MatchedTransition modifier and related functionality.
final class MatchedTransitionTests: XCTestCase {
    
    // MARK: - Modifier Creation Tests
    
    func testModifierCreation() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(id: .card, in: namespace)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testModifierWithCustomProperties() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        properties: [.position, .size]
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testModifierWithCustomAnchor() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        anchor: .topLeading
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Properties Tests
    
    func testPropertiesFrame() {
        let props: FluidTransitionProperties = .frame
        XCTAssertTrue(props.contains(.frame))
        XCTAssertFalse(props.contains(.position))
        XCTAssertFalse(props.contains(.size))
    }
    
    func testPropertiesPosition() {
        let props: FluidTransitionProperties = .position
        XCTAssertTrue(props.contains(.position))
        XCTAssertFalse(props.contains(.frame))
    }
    
    func testPropertiesSize() {
        let props: FluidTransitionProperties = .size
        XCTAssertTrue(props.contains(.size))
        XCTAssertFalse(props.contains(.frame))
    }
    
    func testPropertiesCombination() {
        let props: FluidTransitionProperties = [.position, .size]
        XCTAssertTrue(props.contains(.position))
        XCTAssertTrue(props.contains(.size))
        XCTAssertFalse(props.contains(.frame))
    }
    
    func testPropertiesDefault() {
        let props: FluidTransitionProperties = .default
        XCTAssertTrue(props.contains(.frame))
        XCTAssertTrue(props.contains(.opacity))
    }
    
    func testPropertiesAll() {
        let props: FluidTransitionProperties = .all
        XCTAssertTrue(props.contains(.frame))
        XCTAssertTrue(props.contains(.position))
        XCTAssertTrue(props.contains(.size))
        XCTAssertTrue(props.contains(.opacity))
    }
    
    // MARK: - Environment Tests
    
    func testEnvironmentModifier() {
        struct TestView: View {
            var body: some View {
                Text("Test")
                    .matchedTransition(id: .card)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testTransitionNamespaceEnvironment() {
        struct ParentView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ChildView()
                    .transitionNamespace(namespace)
            }
        }
        
        struct ChildView: View {
            var body: some View {
                Text("Child")
            }
        }
        
        let view = ParentView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Multiple IDs Tests
    
    func testMultipleMatchedViews() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                VStack {
                    Text("One")
                        .matchedTransition(id: .item(0), in: namespace)
                    Text("Two")
                        .matchedTransition(id: .item(1), in: namespace)
                    Text("Three")
                        .matchedTransition(id: .item(2), in: namespace)
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDifferentTransitionIDs() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                VStack {
                    Text("Card")
                        .matchedTransition(id: .card, in: namespace)
                    Text("Image")
                        .matchedTransition(id: .image, in: namespace)
                    Text("Title")
                        .matchedTransition(id: .title, in: namespace)
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Debug Overlay Tests
    
    func testDebugOverlay() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(id: .card, in: namespace)
                    .debugTransitions()
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDebugOverlayWithOptions() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(id: .card, in: namespace)
                    .debugTransitions(
                        label: "Test",
                        showBounds: true,
                        showAnchor: true,
                        color: .blue
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDebugTransitionWithID() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .matchedTransition(id: .card, in: namespace)
                    .debugTransition(id: .card)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Source/Destination Tests
    
    func testSourceView() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Source")
                    .matchedTransition(id: .card, in: namespace, isSource: true)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDestinationView() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Destination")
                    .matchedTransition(id: .card, in: namespace, isSource: false)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testSourceAndDestinationPair() {
        struct TestView: View {
            @TransitionNamespace var namespace
            @State private var showDestination = false
            
            var body: some View {
                VStack {
                    if !showDestination {
                        Text("Source")
                            .matchedTransition(id: .card, in: namespace, isSource: true)
                    } else {
                        Text("Destination")
                            .matchedTransition(id: .card, in: namespace, isSource: false)
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - TransitionID Tests
    
    func testTransitionIDEquality() {
        let id1 = TransitionID.card
        let id2 = TransitionID.card
        XCTAssertEqual(id1, id2)
    }
    
    func testTransitionIDInequality() {
        let id1 = TransitionID.card
        let id2 = TransitionID.image
        XCTAssertNotEqual(id1, id2)
    }
    
    func testTransitionIDWithIndex() {
        let id1 = TransitionID.item(0)
        let id2 = TransitionID.item(0)
        let id3 = TransitionID.item(1)
        
        XCTAssertEqual(id1, id2)
        XCTAssertNotEqual(id1, id3)
    }
    
    func testTransitionIDWithUUID() {
        let uuid = UUID()
        let id1 = TransitionID.item(uuid)
        let id2 = TransitionID.item(uuid)
        
        XCTAssertEqual(id1, id2)
    }
}


