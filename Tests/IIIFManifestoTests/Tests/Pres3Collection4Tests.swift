import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 Collection4")
struct Pres3Collection4Tests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3collection4"))
        guard let parsedCollection = try parseManifest(data) as? Collection else {
            throw TestError.parseError("Failed to parse as Collection")
        }
        collection = parsedCollection
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(collection != nil)
    }

    @Test("has collections")
    func testHasCollections() throws {
        let c = try #require(collection)
        let collections = c.getCollections()
        #expect(collections.count == 3)
    }
}
