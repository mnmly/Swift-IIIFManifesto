import Foundation

/// Represents an Annotation List in IIIF Presentation API 2.x
public class AnnotationList: ManifestResource {
    public var label: String
    public var isLoaded: Bool = false

    public init(label: String, jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        self.label = label
        super.init(jsonDict, options: options)
    }

    public func getLabel() -> String {
        return label
    }

    public func getResources() -> [Annotation] {
        guard let resources = __jsonld["resources"] as? [[String: Any]] else {
            return []
        }
        return resources.map { Annotation($0, options: options) }
    }

    /*
    public func load() async throws -> AnnotationList {
        if isLoaded { return self }
        
        guard let id = getId() else { return self }
        let data = try await Utils.loadManifest(id)
        if let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            self.__jsonld = dict
            self.isLoaded = true
        }
        return self
    }
    */
}
