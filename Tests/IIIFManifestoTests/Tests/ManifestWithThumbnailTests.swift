import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Manifest With Thumbnail")
struct ManifestWithThumbnailTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "manifestwiththumbnail"))
        guard let parsedManifest = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = parsedManifest
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("can find thumbnail")
    func testCanFindThumbnail() throws {
        let m = try #require(manifest)
        let thumbnail = m.getThumbnailObject()
        #expect(thumbnail != nil)
    }

    @Test("has correct id")
    func testHasCorrectId() throws {
        let m = try #require(manifest)
        let thumbnail = try #require(m.getThumbnailObject())
        #expect(thumbnail.id == "http://example.org/images/book1-page1/full/80,100/0/default.jpg")
    }

    @Test("has correct type")
    func testHasCorrectType() throws {
        let m = try #require(manifest)
        let thumbnail = try #require(m.getThumbnailObject())
        let type = thumbnail.getType()
        #expect(type?.lowercased() == "image")
    }

    @Test("has correct dimensions")
    func testHasCorrectDimensions() throws {
        let m = try #require(manifest)
        let thumbnail = try #require(m.getThumbnailObject())
        #expect(thumbnail.getWidth() == 90)
        #expect(thumbnail.getHeight() == 100)
    }
}
