import XCTest
import SwiftUI
@testable import FluidTransitions

/// Performance tests for MatchedTransition system.
final class MatchedTransitionPerformanceTests: XCTestCase {
    
    // MARK: - Modifier Creation Performance
    
    func testModifierCreationPerformance() {
        measure {
            for i in 0..<1000 {
                let id = TransitionID.item(i)
                let namespace = Namespace().wrappedValue
                _ = MatchedTransitionModifier(
                    id: id,
                    namespace: namespace,
                    properties: .frame,
                    anchor: .center,
                    isSource: true
                )
            }
        }
    }
    
    func testTransitionIDCreationPerformance() {
        measure {
            for i in 0..<10000 {
                _ = TransitionID.item(i)
            }
        }
    }
    
    func testTransitionIDWithUUIDPerformance() {
        measure {
            for _ in 0..<1000 {
                let uuid = UUID()
                _ = TransitionID.item(uuid)
            }
        }
    }
    
    // MARK: - Property Conversion Performance
    
    func testPropertyConversionPerformance() {
        let modifier = MatchedTransitionModifier(
            id: .card,
            namespace: Namespace().wrappedValue,
            properties: [.frame, .position, .size],
            anchor: .center,
            isSource: true
        )
        
        measure {
            for _ in 0..<10000 {
                _ = modifier
            }
        }
    }
    
    // MARK: - Multiple Views Performance
    
    func testMultipleViewsCreationPerformance() {
        struct TestView: View {
            @TransitionNamespace var namespace
            let count: Int
            
            var body: some View {
                VStack {
                    ForEach(0..<count, id: \.self) { index in
                        Rectangle()
                            .frame(height: 50)
                            .matchedTransition(id: .item(index), in: namespace)
                    }
                }
            }
        }
        
        measure {
            _ = TestView(count: 100)
        }
    }
    
    // MARK: - TransitionID Hash Performance
    
    func testTransitionIDHashingPerformance() {
        let ids = (0..<1000).map { TransitionID.item($0) }
        
        measure {
            var dict: [TransitionID: Int] = [:]
            for (index, id) in ids.enumerated() {
                dict[id] = index
            }
        }
    }
    
    func testTransitionIDEqualityPerformance() {
        let ids = (0..<1000).map { TransitionID.item($0) }
        
        measure {
            for i in 0..<ids.count {
                for j in 0..<ids.count {
                    _ = ids[i] == ids[j]
                }
            }
        }
    }
    
    // MARK: - Property Operations Performance
    
    func testPropertyContainsPerformance() {
        let properties: FluidTransitionProperties = [.frame, .position, .size, .opacity]
        
        measure {
            for _ in 0..<100000 {
                _ = properties.contains(.frame)
                _ = properties.contains(.position)
                _ = properties.contains(.size)
                _ = properties.contains(.opacity)
            }
        }
    }
    
    func testPropertyInsertPerformance() {
        measure {
            for _ in 0..<10000 {
                var properties: FluidTransitionProperties = []
                properties.insert(.frame)
                properties.insert(.position)
                properties.insert(.size)
                properties.insert(.opacity)
            }
        }
    }
    
    // MARK: - Debug Overlay Performance
    
    func testDebugOverlayPerformance() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                VStack {
                    ForEach(0..<50, id: \.self) { index in
                        Rectangle()
                            .frame(height: 50)
                            .matchedTransition(id: .item(index), in: namespace)
                            .debugTransitions()
                    }
                }
            }
        }
        
        measure {
            _ = TestView()
        }
    }
    
    // MARK: - Environment Injection Performance
    
    func testEnvironmentInjectionPerformance() {
        struct ParentView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                VStack {
                    ForEach(0..<50, id: \.self) { _ in
                        ChildView()
                            .transitionNamespace(namespace)
                    }
                }
            }
        }
        
        struct ChildView: View {
            var body: some View {
                Text("Child")
                    .matchedTransition(id: .card)
            }
        }
        
        measure {
            _ = ParentView()
        }
    }
    
    // MARK: - Complex Layout Performance
    
    func testComplexLayoutPerformance() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(0..<100, id: \.self) { index in
                            HStack {
                                Circle()
                                    .frame(width: 50, height: 50)
                                    .matchedTransition(id: .item(index), in: namespace)
                                
                                VStack(alignment: .leading) {
                                    Text("Title \(index)")
                                        .matchedTransition(
                                            id: .prefixed("title", TransitionID.item(index)),
                                            in: namespace
                                        )
                                    
                                    Text("Subtitle \(index)")
                                        .matchedTransition(
                                            id: .prefixed("subtitle", TransitionID.item(index)),
                                            in: namespace
                                        )
                                }
                            }
                        }
                    }
                }
            }
        }
        
        measure {
            _ = TestView()
        }
    }
    
    // MARK: - Memory Performance
    
    func testMemoryUsageForManyTransitions() {
        struct TestView: View {
            @TransitionNamespace var namespace
            
            var body: some View {
                ScrollView {
                    LazyVStack {
                        ForEach(0..<1000, id: \.self) { index in
                            Rectangle()
                                .frame(height: 100)
                                .matchedTransition(id: .item(index), in: namespace)
                        }
                    }
                }
            }
        }
        
        measureMetrics([.wallClockTime], automaticallyStartMeasuring: false) {
            startMeasuring()
            _ = TestView()
            stopMeasuring()
        }
    }
}


