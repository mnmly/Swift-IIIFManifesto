import Testing
import Foundation
@testable import IIIFManifesto

@Suite("Utils Traversal Tests")
struct UtilsTraversalTests {
    
    let complexData: [String: Any] = [
        "id": "root",
        "items": [
            [
                "id": "child1",
                "subitems": [
                    ["id": "grandchild1", "value": "found-me"]
                ]
            ],
            [
                "@id": "child2",
                "nested": ["@id": "grandchild2"]
            ]
        ]
    ]

    @Test("Test Traverse and Find")
    func testTraverseAndFind() {
        let found = Utils.traverseAndFind(complexData, k: "id", v: "grandchild1")
        #expect(found != nil)
        #expect(found?["value"] as? String == "found-me")
        
        let foundV2 = Utils.traverseAndFind(complexData, k: "@id", v: "grandchild2")
        #expect(foundV2 != nil)
    }

    @Test("Test Get Resource By ID")
    func testGetResourceById() throws {
        let jsonData = try JSONSerialization.data(withJSONObject: complexData)
        let resource = IIIFResource(jsonData)
        
        let found = Utils.getResourceById(resource, id: "grandchild1")
        #expect(found != nil)
        #expect(found?["id"] as? String == "grandchild1")
    }
}
