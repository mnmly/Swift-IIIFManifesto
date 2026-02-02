import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 Collection2")
struct Pres3Collection2Tests {
    var collection: Collection?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3collection2"))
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
        #expect(manifests.count > 0)
    }

    @Test("has manifest thumbnail")
    func testHasManifestThumbnail() throws {
        let c = try #require(collection)
        let manifests = c.getManifests()
        let thumbnail = manifests[0].getThumbnailObject()
        #expect(thumbnail != nil)
    }

    @Test("has correct thumbnail id")
    func testHasCorrectThumbnailId() throws {
        let c = try #require(collection)
        let manifests = c.getManifests()
        let thumbnail = try #require(manifests[0].getThumbnailObject())
        #expect(thumbnail.id == "https://example.org/img/thumb1.jpg")
    }

    @Test("has correct thumbnail type")
    func testHasCorrectThumbnailType() throws {
        let c = try #require(collection)
        let manifests = c.getManifests()
        let thumbnail = try #require(manifests[0].getThumbnailObject())
        let type = thumbnail.getType()
        #expect(type?.lowercased() == "image")
    }

    @Test("has correct thumbnail dimensions")
    func testHasCorrectThumbnailDimensions() throws {
        let c = try #require(collection)
        let manifests = c.getManifests()
        let thumbnail = try #require(manifests[0].getThumbnailObject())
        #expect(thumbnail.getWidth() == 90)
        #expect(thumbnail.getHeight() == 100)
    }
}
