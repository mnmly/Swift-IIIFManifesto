import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 Collection")
struct Pres3CollectionTests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3collection"))
        guard let parsedCollection = try parseManifest(data) as? Collection else {
            throw TestError.parseError("Failed to parse as Collection")
        }
        collection = parsedCollection
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(collection != nil)
    }

    @Test("has a viewingdirection of right-to-left")
    func testHasViewingDirection() throws {
        let viewingDirection = try #require(collection).getViewingDirection()
        #expect(viewingDirection == "right-to-left")
    }

    @Test("has a IIIFResourceType property of collection")
    func testHasCorrectType() throws {
        let type = try #require(collection).getIIIFResourceType()
        #expect(type == "Collection")
        #expect(try #require(collection).isManifest() == false)
    }

    @Test("has a behavior")
    func testHasBehavior() throws {
        let behavior = try #require(collection).getBehavior()
        #expect(behavior == "individuals")
    }
}
