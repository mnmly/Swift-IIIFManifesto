import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Presentation 3")
struct Pres3Tests {
    var manifest: Manifest?

    init() async throws {
        let data = try await loadFixture(Fixtures.fileName(for: "pres3"))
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
        let metadata = try #require(manifest).getMetadata()
        #expect(metadata.count > 0)

        let firstItem = metadata[0]
        let labelValue = try #require(firstItem.label).getValue()
        #expect(labelValue == "Author")
    }

    @Test("has a sequence")
    func testHasSequence() throws {
        let seq = try #require(manifest).getSequenceByIndex(0)
        #expect(seq != nil)
    }

    @Test("has a canvas")
    func testHasCanvas() throws {
        let m = try #require(manifest)
        let seq = try #require(m.getSequenceByIndex(0))
        let canvases = seq.getCanvases()
        #expect(canvases.count > 0)
    }

    @Test("has an annotation body")
    func testHasAnnotationBody() throws {
        let m = try #require(manifest)
        let seq = try #require(m.getSequenceByIndex(0))
        let canv = seq.getCanvases()[0]
        let content = canv.getContent()
        #expect(content.count > 0)

        let annot = content[0]
        let bodies = annot.getBody()
        #expect(bodies.count > 0)
    }

    @Test("has a label")
    func testHasLabel() throws {
        let m = try #require(manifest)
        let seq = try #require(m.getSequenceByIndex(0))
        let canv = seq.getCanvases()[0]
        let content = canv.getContent()
        let annot = content[0]
        let bodyItem = annot.getBody()[0]

        let label = try #require(bodyItem.getLabel())
        let labelValue = label.getValue()
        #expect(labelValue == "Page 1")
    }

    @Test("has a logo")
    func testHasLogo() throws {
        let logo = try #require(manifest).getLogo()
        #expect(logo == "https://example.org/logos/institution1.jpg")
    }

    @Test("has a rights")
    func testHasRights() throws {
        let rights = try #require(manifest).getRights()
        #expect(rights == "http://example.org/license.html")
    }
}
