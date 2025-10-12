import XCTest
@testable import FluidTransitions

/// Performance tests for FluidTransitions
///
/// These tests measure the performance of core operations to ensure
/// the library maintains good performance characteristics.
final class PerformanceTests: XCTestCase {
    
    // MARK: - TransitionID Performance
    
    func testTransitionIDCreationPerformance() {
        measure {
            for i in 0..<10000 {
                _ = TransitionID("test-id-\(i)")
            }
        }
    }
    
    func testTransitionIDEqualityPerformance() {
        let ids = (0..<1000).map { TransitionID("test-\($0)") }
        let targetID = TransitionID("test-500")
        
        measure {
            for id in ids {
                _ = id == targetID
            }
        }
    }
    
    func testTransitionIDHashingPerformance() {
        let ids = (0..<1000).map { TransitionID("test-\($0)") }
        
        measure {
            var set = Set<TransitionID>()
            for id in ids {
                set.insert(id)
            }
        }
    }
    
    func testTransitionIDFactoryMethodPerformance() {
        measure {
            for i in 0..<10000 {
                _ = TransitionID.item(i)
            }
        }
    }
    
    func testTransitionIDPrefixedPerformance() {
        measure {
            for i in 0..<10000 {
                _ = TransitionID.prefixed("prefix", "identifier-\(i)")
            }
        }
    }
    
    // MARK: - Configuration Performance
    
    func testTransitionConfigurationCreationPerformance() {
        measure {
            for _ in 0..<1000 {
                _ = TransitionConfiguration(
                    properties: [.frame, .opacity],
                    duration: 0.3,
                    delay: 0.0
                )
            }
        }
    }
    
    func testFluidTransitionPropertiesPerformance() {
        measure {
            for _ in 0..<10000 {
                let props: FluidTransitionProperties = [.frame, .opacity, .scale]
                _ = props.contains(.frame)
                _ = props.contains(.opacity)
                _ = props.contains(.scale)
            }
        }
    }
    
    func testFluidTransitionPropertiesUnionPerformance() {
        let props1: FluidTransitionProperties = [.frame, .opacity]
        let props2: FluidTransitionProperties = [.scale, .rotation]
        
        measure {
            for _ in 0..<10000 {
                _ = props1.union(props2)
            }
        }
    }
    
    // MARK: - Memory Performance
    
    func testTransitionIDMemoryFootprint() {
        // Test that creating many TransitionIDs doesn't cause memory issues
        var ids: [TransitionID] = []
        
        measure {
            ids.removeAll()
            for i in 0..<10000 {
                ids.append(TransitionID("test-\(i)"))
            }
        }
    }
    
    func testSetLookupPerformance() {
        let ids = Set((0..<1000).map { TransitionID("test-\($0)") })
        let lookupID = TransitionID("test-750")
        
        measure {
            for _ in 0..<10000 {
                _ = ids.contains(lookupID)
            }
        }
    }
    
    // MARK: - Baseline Benchmarks
    
    func testBaselineTransitionIDPerformance() {
        // Baseline: String comparison
        let strings = (0..<1000).map { "test-\($0)" }
        let target = "test-500"
        
        measure {
            for string in strings {
                _ = string == target
            }
        }
    }
}

