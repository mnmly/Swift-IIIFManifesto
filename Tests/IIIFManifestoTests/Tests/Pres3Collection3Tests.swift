import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 Collection3")
struct Pres3Collection3Tests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3collection3"))
        guard let parsedCollection = try parseManifest(data) as? Collection else {
            throw TestError.parseError("Failed to parse as Collection")
        }
        collection = parsedCollection
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(collection != nil)
    }

    @Test("has manifests")
    func testHasManifests() throws {
        let c = try #require(collection)
        let manifests = c.getManifests()
        #expect(manifests.count == 3)
    }
}
