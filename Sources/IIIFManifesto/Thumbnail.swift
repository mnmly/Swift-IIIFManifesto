import Foundation

/// Represents a Thumbnail in IIIF Presentation API
public class Thumbnail: ManifestResource {
    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getType() -> String? {
        let rawType = __jsonld["type"] as? String ?? __jsonld["@type"] as? String
        return Utils.normalizeType(rawType)
    }

    public func getWidth() -> Int? {
        return __jsonld["width"] as? Int
    }

    public func getHeight() -> Int? {
        return __jsonld["height"] as? Int
    }
}
