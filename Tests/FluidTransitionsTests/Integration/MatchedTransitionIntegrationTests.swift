import XCTest
import SwiftUI
@testable import FluidTransitions

/// Integration tests for MatchedTransition system with real-world scenarios.
final class MatchedTransitionIntegrationTests: XCTestCase {
    
    // MARK: - Basic Integration Tests
    
    func testBasicMatchedTransition() {
        struct TestView: View {
            @TransitionNamespace var transition
            @State var isExpanded = false
            
            var body: some View {
                VStack {
                    if isExpanded {
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 300, height: 300)
                            .matchedTransition(id: .card, in: transition)
                    } else {
                        Circle()
                            .fill(.blue)
                            .frame(width: 100, height: 100)
                            .matchedTransition(id: .card, in: transition)
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testCardExpansion() {
        struct CardView: View {
            @TransitionNamespace var namespace
            @State private var isExpanded = false
            
            var body: some View {
                ZStack {
                    if isExpanded {
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.blue)
                            .frame(maxWidth: .infinity)
                            .frame(height: 400)
                            .matchedTransition(id: .card, in: namespace)
                    } else {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.blue)
                            .frame(width: 200, height: 120)
                            .matchedTransition(id: .card, in: namespace)
                    }
                }
            }
        }
        
        let view = CardView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Environment Integration Tests
    
    func testEnvironmentInjection() {
        struct ParentView: View {
            @TransitionNamespace var transition
            
            var body: some View {
                ChildView()
                    .transitionNamespace(transition)
            }
        }
        
        struct ChildView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                if let namespace {
                    Text("Child")
                        .matchedTransition(id: .card, in: namespace)
                } else {
                    Text("Child")
                }
            }
        }
        
        let view = ParentView()
        XCTAssertNotNil(view)
    }
    
    func testNestedEnvironmentInjection() {
        struct GrandparentView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ParentView()
                    .transitionNamespace(namespace)
            }
        }
        
        struct ParentView: View {
            var body: some View {
                ChildView()
            }
        }
        
        struct ChildView: View {
            var body: some View {
                Text("Child")
                    .matchedTransition(id: .card)
            }
        }
        
        let view = GrandparentView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Multiple Views Integration Tests
    
    func testMultipleMatchedViews() {
        struct TestView: View {
            @TransitionNamespace var transition
            @State private var isExpanded = false
            
            var body: some View {
                VStack {
                    if isExpanded {
                        expandedView
                    } else {
                        compactView
                    }
                }
            }
            
            var compactView: some View {
                HStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 50, height: 50)
                        .matchedTransition(id: .image, in: transition)
                    
                    VStack {
                        Text("Title")
                            .matchedTransition(id: .title, in: transition)
                        Text("Subtitle")
                            .matchedTransition(id: .subtitle, in: transition)
                    }
                }
            }
            
            var expandedView: some View {
                VStack {
                    Circle()
                        .fill(.blue)
                        .frame(width: 120, height: 120)
                        .matchedTransition(id: .image, in: transition)
                    
                    Text("Title")
                        .font(.largeTitle)
                        .matchedTransition(id: .title, in: transition)
                    
                    Text("Subtitle")
                        .font(.title2)
                        .matchedTransition(id: .subtitle, in: transition)
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testListToDetailTransition() {
        struct Item: Identifiable {
            let id = UUID()
            let title: String
        }
        
        struct ListView: View {
            @TransitionNamespace var namespace
            let items = [
                Item(title: "One"),
                Item(title: "Two"),
                Item(title: "Three")
            ]
            
            var body: some View {
                List(items) { item in
                    Text(item.title)
                        .matchedTransition(id: .item(item.id), in: namespace)
                }
            }
        }
        
        let view = ListView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Property Combination Tests
    
    func testFrameProperty() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        properties: .frame
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testPositionAndSizeProperties() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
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
    
    func testAllProperties() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        properties: .all
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Anchor Point Tests
    
    func testCenterAnchor() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        anchor: .center
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testTopLeadingAnchor() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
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
    
    func testBottomTrailingAnchor() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedTransition(
                        id: .card,
                        in: namespace,
                        anchor: .bottomTrailing
                    )
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Complex Layout Tests
    
    func testNavigationStackIntegration() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                NavigationStack {
                    List(0..<5) { index in
                        NavigationLink(value: index) {
                            Text("Item \(index)")
                                .matchedTransition(id: .item(index), in: namespace)
                        }
                    }
                    .navigationDestination(for: Int.self) { index in
                        Text("Detail \(index)")
                            .matchedTransition(id: .item(index), in: namespace)
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testScrollViewIntegration() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ScrollView {
                    LazyVStack {
                        ForEach(0..<20) { index in
                            Rectangle()
                                .frame(height: 100)
                                .matchedTransition(id: .item(index), in: namespace)
                        }
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testGridIntegration() {
        struct TestView: View {
            @TransitionNamespace var namespace
            let columns = [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ]
            
            var body: some View {
                ScrollView {
                    LazyVGrid(columns: columns) {
                        ForEach(0..<12) { index in
                            Rectangle()
                                .aspectRatio(1, contentMode: .fit)
                                .matchedTransition(id: .item(index), in: namespace)
                        }
                    }
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    // MARK: - Debug Integration Tests
    
    func testDebugWithTransition() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Rectangle()
                    .matchedTransition(id: .card, in: namespace)
                    .debugTransitions()
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testDebugWithMultipleViews() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                VStack {
                    Rectangle()
                        .matchedTransition(id: .card, in: namespace)
                        .debugTransition(id: .card, color: .red)
                    
                    Circle()
                        .matchedTransition(id: .image, in: namespace)
                        .debugTransition(id: .image, color: .blue)
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
}


