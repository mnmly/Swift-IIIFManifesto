import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 PDF")
struct Pres3PDFTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3pdf"))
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
        #expect(canvas.id == "http://tomcrane.github.io/scratch/manifests/3/canvas/99")
    }

    @Test("canvas has pdf")
    func testCanvasHasPDF() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        #expect(body.id == "https://dlcs.io/file/wellcome/1/caf18956-8f79-4fe6-8988-af329b036416")
    }
}
