import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Members")
struct MembersTests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "members"))
        guard let parsedCollection = try parseManifest(data) as? Collection else {
            throw TestError.parseError("Failed to parse as Collection")
        }
        collection = parsedCollection
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(collection != nil)
    }

    @Test("has a members count of 4")
    func testHasMembersCount() throws {
        let c = try #require(collection)
        #expect(c.getTotalItems() == 4)
    }
}
