import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Collection With Thumbnail")
struct CollectionWithThumbnailTests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "collectionwiththumbnail"))
        guard let parsedCollection = try parseManifest(data) as? Collection else {
            throw TestError.parseError("Failed to parse as Collection")
        }
        collection = parsedCollection
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(collection != nil)
    }

    @Test("can find thumbnail")
    func testCanFindThumbnail() throws {
        let c = try #require(collection)
        let thumbnail = c.getThumbnailObject()
        #expect(thumbnail != nil)
    }

    @Test("has correct id")
    func testHasCorrectId() throws {
        let c = try #require(collection)
        let thumbnail = try #require(c.getThumbnailObject())
        #expect(thumbnail.id == "http://example.org/images/book1-page1/full/80,100/0/default.jpg")
    }

    @Test("has correct type")
    func testHasCorrectType() throws {
        let c = try #require(collection)
        let thumbnail = try #require(c.getThumbnailObject())
        let type = thumbnail.getType()
        #expect(type?.lowercased() == "image")
    }

    @Test("has correct dimensions")
    func testHasCorrectDimensions() throws {
        let c = try #require(collection)
        let thumbnail = try #require(c.getThumbnailObject())
        #expect(thumbnail.getWidth() == 90)
        #expect(thumbnail.getHeight() == 100)
    }

    @Test("has a viewingHint")
    func testHasViewingHint() throws {
        let c = try #require(collection)
        #expect(c.getViewingHint() == "individuals")
    }
}
