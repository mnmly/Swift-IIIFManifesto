import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Manifest Ranges")
struct ManifestRangeTests {
    
    @Test("Parse Structures")
    func testParseStructures() {
        let json: [String: Any] = [
            "type": "Manifest",
            "structures": [
                [
                    "id": "http://example.org/range/1",
                    "type": "Range",
                    "label": ["en": ["Range 1"]],
                    "items": [
                        [
                            "id": "http://example.org/range/1-1",
                            "type": "Range",
                            "label": ["en": ["Range 1-1"]],
                            "items": [
                                [
                                    "id": "http://example.org/canvas/1",
                                    "type": "Canvas"
                                ]
                            ]
                        ]
                    ]
                ]
            ]
        ]
        
        let manifest = Manifest(json)
        let topRanges = manifest.getTopRanges()
        #expect(topRanges.count == 1)
        
        let range1 = topRanges[0]
        #expect(range1.getLabel()?.getValue() == "Range 1")
        #expect(range1.getRanges().count == 1)
        
        let range11 = range1.getRanges()[0]
        #expect(range11.getLabel()?.getValue() == "Range 1-1")
        #expect(range11.getCanvasIds() == ["http://example.org/canvas/1"])
    }
    
    @Test("Tree Generation")
    func testTreeGeneration() {
        let json: [String: Any] = [
            "label": ["en": ["Manifest Label"]],
            "structures": [
                [
                    "id": "http://example.org/range/1",
                    "type": "Range",
                    "label": ["en": ["Range 1"]],
                    "items": [
                        [
                            "id": "http://example.org/range/1-1",
                            "type": "Range",
                            "label": ["en": ["Range 1-1"]],
                            "items": []
                        ]
                    ]
                ]
            ]
        ]
        
        let manifest = Manifest(json)
        let tree = manifest.getDefaultTree()
        
        #expect(tree.label == "root")
        // If there's one top range, its children become the top level nodes
        #expect(tree.children.count == 1)
        
        let node11 = tree.children[0]
        #expect(node11.label == "Range 1-1")
        #expect(node11.id == "0-0")
    }
}
