import XCTest
@testable import FluidTransitions

final class FluidTransitionsTests: XCTestCase {
    
    func testFrameworkVersion() {
        XCTAssertEqual(fluidTransitionsVersion, "1.0.0")
    }
    
    func testFrameworkIdentifier() {
        XCTAssertEqual(fluidTransitionsIdentifier, "com.rmar-dev.FluidTransitions")
    }
}
