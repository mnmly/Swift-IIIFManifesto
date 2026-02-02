import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Default Label")
struct DefaultLabelTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "defaultlabel"))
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
        #expect(canvas != nil)
    }

    @Test("has a canvas label")
    func testHasCanvasLabel() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let label = try #require(canvas.getLabel())
        let labelValue = label.getValue()
        #expect(labelValue == "Abyssinian")
    }

    @Test("has a canvas default label")
    func testHasCanvasDefaultLabel() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let label = canvas.getDefaultLabel()
        #expect(label == "Abyssinian")
    }

    @Test("has an annotation body")
    func testHasAnnotationBody() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        #expect(body != nil)
    }

    @Test("has an annotation label")
    func testHasAnnotationLabel() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        let label = try #require(body.getLabel())
        let labelValue = label.getValue()
        #expect(labelValue == "Abyssinian")
    }

    @Test("has an annotation default label")
    func testHasAnnotationDefaultLabel() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let content = canvas.getContent()
        let annotation = content[0]
        let body = annotation.getBody()[0]
        let label = body.getDefaultLabel()
        #expect(label == "Abyssinian")
    }
}
