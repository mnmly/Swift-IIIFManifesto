import Foundation

/// Represents an Annotation Page in IIIF Presentation API 3
public class AnnotationPage: ManifestResource {
    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getAnnotations() -> [Annotation] {
        guard let items = __jsonld["items"] as? [[String: Any]] else {
            return []
        }
        return items.map { Annotation($0, options: options) }
    }
}
