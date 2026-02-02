import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 3D")
struct Pres33DTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres33d"))
        guard let parsedManifest = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = parsedManifest
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("has manifest thumbnail")
    func testHasManifestThumbnail() throws {
        let m = try #require(manifest)
        let thumbnail = m.getThumbnailObject()
        #expect(thumbnail != nil)
    }

    @Test("has correct manifest thumbnail id")
    func testHasCorrectManifestThumbnailId() throws {
        let m = try #require(manifest)
        let thumbnail = try #require(m.getThumbnailObject())
        #expect(thumbnail.id == "http://files.universalviewer.io/manifests/nelis/animal-skull/thumb.jpg")
    }

    @Test("has a sequence")
    func testHasSequence() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        #expect(sequence != nil)
    }

    @Test("has thumbnails")
    func testHasThumbnails() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let thumbnails = sequence.getThumbnails()
        #expect(thumbnails.count == 1)
        let thumbnail = thumbnails[0]
        #expect(thumbnail.id == "http://files.universalviewer.io/manifests/nelis/animal-skull/thumb2.jpg")
    }

    @Test("has a canvas")
    func testHasCanvas() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        #expect(canvas.id == "http://tomcrane.github.io/scratch/manifests/3/canvas/3d")
    }

    @Test("has canvas thumbnail")
    func testHasCanvasThumbnail() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let thumbnail = canvas.getThumbnailObject()
        #expect(thumbnail != nil)
    }

    @Test("has correct canvas thumbnail id")
    func testHasCorrectCanvasThumbnailId() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let thumbnail = try #require(canvas.getThumbnailObject())
        #expect(thumbnail.id == "http://files.universalviewer.io/manifests/nelis/animal-skull/thumb2.jpg")
    }

    @Test("canvas has 3d")
    func testCanvasHas3D() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        #expect(body.id == "http://files.universalviewer.io/manifests/nelis/animal-skull/animal-skull.json")
    }

    @Test("canvas has label")
    func testCanvasHasLabel() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        let label = try #require(body.getLabel()).getValue()
        #expect(label == "Animal Skull")
    }
}
