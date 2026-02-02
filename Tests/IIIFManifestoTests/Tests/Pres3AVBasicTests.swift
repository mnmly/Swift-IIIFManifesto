import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 AV Basic")
struct Pres3AVBasicTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3avbasic"))
        guard let parsedManifest = try parseManifest(data) as? Manifest else {
            throw TestError.parseError("Failed to parse as Manifest")
        }
        manifest = parsedManifest
    }

    @Test("loads successfully")
    func testLoadsSuccessfully() throws {
        #expect(manifest != nil)
    }

    @Test("has a sequence")
    func testHasSequence() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        #expect(sequence != nil)
    }

    @Test("has a canvas")
    func testHasCanvas() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        #expect(canvas.id == "http://tomcrane.github.io/scratch/manifests/3/canvas/1")
    }

    @Test("canvas has AV")
    func testCanvasHasAV() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        #expect(body.id == "http://example.org/foo.mp4")
    }

    @Test("has a second canvas")
    func testHasSecondCanvas() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[1]
        #expect(canvas.id == "http://tomcrane.github.io/scratch/manifests/3/canvas/2")
    }

    @Test("second canvas has AV")
    func testSecondCanvasHasAV() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[1]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        #expect(body.id == "http://example.org/iiif/foo2.mp3")
    }
}
