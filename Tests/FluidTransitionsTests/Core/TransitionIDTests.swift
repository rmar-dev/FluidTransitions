import XCTest
@testable import FluidTransitions

final class TransitionIDTests: XCTestCase {
    
    func testInitialization() {
        let id = TransitionID("test-id")
        XCTAssertEqual(id.description, "TransitionID(test-id)")
    }
    
    func testEquality() {
        let id1 = TransitionID("same")
        let id2 = TransitionID("same")
        let id3 = TransitionID("different")
        
        XCTAssertEqual(id1, id2)
        XCTAssertNotEqual(id1, id3)
    }
    
    func testHashable() {
        let id1 = TransitionID("hash-test")
        let id2 = TransitionID("hash-test")
        
        var set = Set<TransitionID>()
        set.insert(id1)
        set.insert(id2)
        
        XCTAssertEqual(set.count, 1)
    }
    
    func testStringLiteralConformance() {
        let id: TransitionID = "string-literal"
        XCTAssertEqual(id.description, "TransitionID(string-literal)")
    }
    
    func testCommonIdentifiers() {
        XCTAssertNotNil(TransitionID.card)
        XCTAssertNotNil(TransitionID.image)
        XCTAssertNotNil(TransitionID.avatar)
        XCTAssertNotNil(TransitionID.background)
        XCTAssertNotNil(TransitionID.title)
        XCTAssertNotNil(TransitionID.subtitle)
        XCTAssertNotNil(TransitionID.button)
        XCTAssertNotNil(TransitionID.icon)
        XCTAssertNotNil(TransitionID.badge)
        XCTAssertNotNil(TransitionID.container)
        XCTAssertNotNil(TransitionID.overlay)
        XCTAssertNotNil(TransitionID.modal)
        
        // Verify they're distinct
        XCTAssertNotEqual(TransitionID.card, TransitionID.image)
        XCTAssertNotEqual(TransitionID.avatar, TransitionID.background)
        XCTAssertNotEqual(TransitionID.title, TransitionID.subtitle)
        XCTAssertNotEqual(TransitionID.button, TransitionID.icon)
    }
    
    func testCommonIdentifiersUniqueness() {
        let identifiers: [TransitionID] = [
            .card, .image, .avatar, .background,
            .title, .subtitle, .button, .icon,
            .badge, .container, .overlay, .modal
        ]
        
        let uniqueSet = Set(identifiers)
        XCTAssertEqual(uniqueSet.count, identifiers.count, "All common identifiers should be unique")
    }
    
    func testItemFactory() {
        let id1 = TransitionID.item(0)
        let id2 = TransitionID.item(1)
        
        XCTAssertNotEqual(id1, id2)
        XCTAssertEqual(id1.description, "TransitionID(item-0)")
        XCTAssertEqual(id2.description, "TransitionID(item-1)")
    }
    
    func testUUIDFactory() {
        let uuid = UUID()
        let id1 = TransitionID.item(uuid)
        let id2 = TransitionID.item(uuid)
        
        XCTAssertEqual(id1, id2)
        XCTAssertTrue(id1.description.contains(uuid.uuidString))
    }
    
    func testPrefixedFactory() {
        let id1 = TransitionID.prefixed("profile", "avatar")
        XCTAssertEqual(id1.description, "TransitionID(profile-avatar)")
        
        let id2 = TransitionID.prefixed("user", "card")
        XCTAssertNotEqual(id1, id2)
        
        let id3 = TransitionID.prefixed("profile", "avatar")
        XCTAssertEqual(id1, id3)
    }
    
    func testPrefixedFactoryWithTransitionID() {
        let baseID = TransitionID.card
        let prefixedID = TransitionID.prefixed("hero", baseID)
        
        XCTAssertEqual(prefixedID.description, "TransitionID(hero-card)")
    }
    
    func testSendableConformance() {
        // TransitionID should be Sendable for concurrent contexts
        let id = TransitionID("sendable-test")
        
        Task {
            let _ = id // Should compile without warnings
        }
    }
    
    // MARK: - Edge Cases
    
    func testEmptyString() {
        let id = TransitionID("")
        XCTAssertEqual(id.description, "TransitionID()")
    }
    
    func testSpecialCharacters() {
        let id = TransitionID("test-id_with.special@chars")
        XCTAssertNotNil(id)
    }
    
    func testLongString() {
        let longString = String(repeating: "a", count: 1000)
        let id = TransitionID(longString)
        XCTAssertNotNil(id)
    }
    
    func testUnicodeCharacters() {
        let id = TransitionID("emoji-🎉-test")
        XCTAssertNotNil(id)
        XCTAssertEqual(id.description, "TransitionID(emoji-🎉-test)")
    }
    
    func testHashCollisionResistance() {
        let id1 = TransitionID("test1")
        let id2 = TransitionID("test2")
        
        var hasher1 = Hasher()
        id1.hash(into: &hasher1)
        let hash1 = hasher1.finalize()
        
        var hasher2 = Hasher()
        id2.hash(into: &hasher2)
        let hash2 = hasher2.finalize()
        
        XCTAssertNotEqual(hash1, hash2)
    }
    
    // MARK: - Performance Tests
    
    func testInitializationPerformance() {
        measure {
            for i in 0..<1000 {
                _ = TransitionID("test-\(i)")
            }
        }
    }
    
    func testEqualityPerformance() {
        let ids = (0..<1000).map { TransitionID("test-\($0)") }
        let compareID = TransitionID("test-500")
        
        measure {
            for id in ids {
                _ = id == compareID
            }
        }
    }
    
    func testHashingPerformance() {
        let ids = (0..<1000).map { TransitionID("test-\($0)") }
        
        measure {
            var set = Set<TransitionID>()
            for id in ids {
                set.insert(id)
            }
        }
    }
    
    func testFactoryMethodPerformance() {
        measure {
            for i in 0..<1000 {
                _ = TransitionID.item(i)
            }
        }
    }
}

