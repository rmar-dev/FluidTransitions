import XCTest
@testable import FluidTransitions

final class FluidTransitionsTests: XCTestCase {
    
    func testFrameworkVersion() {
        XCTAssertEqual(FluidTransitions.version, "0.1.0-sprint1")
    }
    
    func testFrameworkBuild() {
        XCTAssertEqual(FluidTransitions.build, 1)
    }
}
