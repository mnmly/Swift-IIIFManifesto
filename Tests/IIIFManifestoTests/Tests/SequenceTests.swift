import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Sequence Tests")
struct SequenceTests {
    
    let v2Manifest: [String: Any] = [
        "@context": "http://iiif.io/api/presentation/2/context.json",
        "@id": "http://example.org/iiif/parent",
        "@type": "sc:Manifest",
        "sequences": [
            [
                "@type": "sc:Sequence",
                "canvases": [
                    ["@id": "c1", "@type": "sc:Canvas", "label": "1"],
                    ["@id": "c2", "@type": "sc:Canvas", "label": "2"],
                    ["@id": "c3", "@type": "sc:Canvas", "label": "3"],
                    ["@id": "c4", "@type": "sc:Canvas", "label": "4"]
                ]
            ]
        ]
    ]

    @Test("Test Canvas Index by Label")
    func testCanvasIndexByLabel() {
        let options = ManifestoOptions(locale: "en-GB")
        let sequenceData = (v2Manifest["sequences"] as! [[String: Any]])[0]
        let sequence = Sequence(sequenceData, options: options)
        
        #expect(sequence.getCanvasIndexByLabel("1") == 0)
        #expect(sequence.getCanvasIndexByLabel("2") == 1)
        #expect(sequence.getCanvasIndexByLabel("03") == 2) // leading zero normalization
        #expect(sequence.getCanvasIndexByLabel("99") == -1)
    }

    @Test("Test Paging Indices - LTR")
    func testPagingIndicesLTR() {
        let sequenceData = (v2Manifest["sequences"] as! [[String: Any]])[0]
        let sequence = Sequence(sequenceData)
        
        // Paged indices for index 1 (page 2) should be [1, 2] if paged
        let indices1 = sequence.getPagedIndices(1)
        #expect(indices1 == [1, 2])
        
        // Paged indices for index 0 (first page) should be [0]
        let indices0 = sequence.getPagedIndices(0)
        #expect(indices0 == [0])
        
        // Paged indices for last index 3 should be [3]
        let indices3 = sequence.getPagedIndices(3)
        #expect(indices3 == [3])
    }
    
    @Test("Test Paging Indices - RTL")
    func testPagingIndicesRTL() {
        var sequenceData = (v2Manifest["sequences"] as! [[String: Any]])[0]
        sequenceData["viewingDirection"] = "right-to-left"
        let sequence = Sequence(sequenceData)
        
        // RTL flip: [1, 2] becomes [2, 1]
        let indices1 = sequence.getPagedIndices(1)
        #expect(indices1 == [2, 1])
    }

    @Test("Test Next/Prev Page Index")
    func testNextPrevPageIndex() {
        let sequenceData = (v2Manifest["sequences"] as! [[String: Any]])[0]
        let sequence = Sequence(sequenceData)
        
        // From page 0, next should be 1
        #expect(sequence.getNextPageIndex(0) == 1)
        
        // From page 1 (which encompasses 1 and 2), next should be index 3
        #expect(sequence.getNextPageIndex(1) == 3)
        
        // From index 3 (last), next should be -1
        #expect(sequence.getNextPageIndex(3) == -1)
        
        // From index 3, prev should be index 2 (which belongs to page [1, 2])
        // Wait, prev of index 3 should be 2.
        #expect(sequence.getPrevPageIndex(3) == 2)
    }
    
    @Test("Test Canvas Mapping and Index Property")
    func testCanvasMapping() {
        let sequenceData = (v2Manifest["sequences"] as! [[String: Any]])[0]
        let sequence = Sequence(sequenceData)
        let canvases = sequence.getCanvases()
        
        #expect(canvases.count == 4)
        #expect(canvases[0].getIndex() == 0)
        #expect(canvases[3].getIndex() == 3)
    }
}
