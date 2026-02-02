import Foundation

/// Represents a Resource in IIIF Presentation API (v2)
public class Resource: ManifestResource {
    public var index: Int = 0

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public func getFormat() -> String? {
        return __jsonld["format"] as? String
    }

    public func getType() -> String? {
        if let type = __jsonld["type"] as? String ?? __jsonld["@type"] as? String {
            return Utils.normalizeType(type)
        }
        return nil
    }

    public func getWidth() -> Int? {
        return __jsonld["width"] as? Int
    }

    public func getHeight() -> Int? {
        return __jsonld["height"] as? Int
    }

    public func getMaxWidth() -> Int? {
        return __jsonld["maxWidth"] as? Int
    }

    public func getMaxHeight() -> Int? {
        if let maxHeight = __jsonld["maxHeight"] as? Int {
            return maxHeight
        }
        // if a maxHeight hasn't been specified, default to maxWidth
        return getMaxWidth()
    }

    public func getResources() -> [Annotation] {
        guard let resources = __jsonld["resources"] as? [[String: Any]] else {
            return []
        }
        return resources.map { Annotation($0, options: options) }
    }
}