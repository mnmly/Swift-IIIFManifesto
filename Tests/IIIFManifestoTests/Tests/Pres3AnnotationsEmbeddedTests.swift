import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Pres3 Annotations Embedded")
struct Pres3AnnotationsEmbeddedTests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3AnnotationsEmbedded"))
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

    @Test("has annotation pages")
    func testHasAnnotationPages() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        #expect(annotationPages.count == 1)
    }

    @Test("annotation page has correct id")
    func testAnnotationPageHasCorrectId() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        let page = annotationPages[0]
        #expect(page.id == "https://iiif.io/api/cookbook/recipe/0266-full-canvas-annotation/canvas-1/annopage-2")
    }

    @Test("annotation page contains annotations")
    func testAnnotationPageContainsAnnotations() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        let annotations = annotationPages[0].getAnnotations()
        #expect(annotations.count == 1)
    }

    @Test("annotation has commenting motivation")
    func testAnnotationHasCommentingMotivation() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        let annotations = annotationPages[0].getAnnotations()
        let annotation = annotations[0]
        #expect(annotation.getMotivation() == "commenting")
    }

    @Test("annotation body has value")
    func testAnnotationBodyHasValue() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        let annotations = annotationPages[0].getAnnotations()
        let annotation = annotations[0]
        let body = annotation.getBody()[0]
        #expect(body.getValue() == "Göttinger Marktplatz mit Gänseliesel Brunnen")
    }

    @Test("annotation body has language")
    func testAnnotationBodyHasLanguage() throws {
        let m = try #require(manifest)
        let sequence = try #require(m.getSequenceByIndex(0))
        let canvas = sequence.getCanvases()[0]
        let annotationPages = canvas.getAnnotations()
        let annotations = annotationPages[0].getAnnotations()
        let annotation = annotations[0]
        let body = annotation.getBody()[0]
        #expect(body.getLanguage() == "de")
    }
}
