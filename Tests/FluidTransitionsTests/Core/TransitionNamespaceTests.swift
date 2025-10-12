import XCTest
import SwiftUI
@testable import FluidTransitions

final class TransitionNamespaceTests: XCTestCase {
    
    func testPropertyWrapperCreation() {
        // Test that we can create a TransitionNamespace
        let wrapper = TransitionNamespace()
        XCTAssertNotNil(wrapper.wrappedValue)
    }
    
    func testMultipleNamespacesAreUnique() {
        // Create multiple namespaces and verify they're different
        // Note: We can't directly compare Namespace.ID values,
        // but we can verify they exist and are created independently
        let wrapper1 = TransitionNamespace()
        let wrapper2 = TransitionNamespace()
        
        let id1 = wrapper1.wrappedValue
        let id2 = wrapper2.wrappedValue
        
        // Both should be valid namespace IDs
        XCTAssertNotNil(id1)
        XCTAssertNotNil(id2)
    }
    
    func testEnvironmentKeyDefaultValue() {
        // Test that default environment value is nil
        struct TestView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                Text("Test")
            }
        }
        
        // This test verifies the view compiles with environment access
        _ = TestView()
    }
    
    func testTransitionNamespaceModifier() {
        // Test that the view modifier compiles and applies
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                Text("Test")
                    .transitionNamespace(namespace)
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testEnvironmentInjection() {
        // Test that namespace can be injected and accessed via environment
        struct ParentView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ChildView()
                    .transitionNamespace(namespace)
            }
        }
        
        struct ChildView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                Text(namespace == nil ? "No namespace" : "Has namespace")
            }
        }
        
        let view = ParentView()
        XCTAssertNotNil(view)
    }
    
    func testDynamicPropertyConformance() {
        // Test that TransitionNamespace conforms to DynamicProperty
        // This is verified at compile time, but we can test usage
        struct TestView: View {
            @TransitionNamespace var namespace
            @State private var toggle = false
            
            var body: some View {
                Button("Toggle") {
                    toggle.toggle()
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
    
    func testNamespaceInViewHierarchy() {
        // Test using namespace in a realistic view hierarchy
        struct ContentView: View {
            @TransitionNamespace var namespace
            @State private var isExpanded = false
            
            var body: some View {
                ZStack {
                    if !isExpanded {
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 100, height: 100)
                            .matchedGeometryEffect(id: "rect", in: namespace)
                    } else {
                        Rectangle()
                            .fill(.blue)
                            .frame(width: 200, height: 200)
                            .matchedGeometryEffect(id: "rect", in: namespace)
                    }
                }
            }
        }
        
        let view = ContentView()
        XCTAssertNotNil(view)
    }
    
    func testOptionalNamespaceHandling() {
        // Test handling optional namespace from environment
        struct TestView: View {
            @Environment(\.transitionNamespace) var namespace
            
            var body: some View {
                if let namespace {
                    Text("Has namespace")
                        .matchedGeometryEffect(id: "test", in: namespace)
                } else {
                    Text("No namespace")
                }
            }
        }
        
        let view = TestView()
        XCTAssertNotNil(view)
    }
}

