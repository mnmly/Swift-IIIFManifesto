import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Canvas Metadata")
struct CanvasMetadataTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "canvasMetadata"))
        guard let parsedManifest = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = parsedManifest
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("has metadata")
    func testHasMetadata() throws {
        let m = try #require(manifest)
        let metadata = m.getMetadata()
        #expect(metadata.count > 0)
    }
}
