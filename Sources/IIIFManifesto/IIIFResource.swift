import Foundation

/// IIIF Resource class for Manifest and Collection (top-level resources)
/// Equivalent to manifesto.js IIIFResource
public class IIIFResource: ManifestResource {
    public let jsonData: Data
    public var defaultTree: TreeNode?
    public var index: Int = -1
    public var isLoaded: Bool = false
    public var parentCollection: Collection?
    public var parentLabel: String?

    public init(_ jsonData: Data, options: ManifestoOptions = ManifestoOptions()) {
        self.jsonData = jsonData

        // Parse JSON
        let dict: [String: Any]
        if let parsed = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
            dict = parsed
        } else {
            dict = [:]
        }

        super.init(dict, options: options)
        if self.options.resource == nil {
            self.options.resource = self
        }
    }

    internal override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        // Serialize back to data
        if let data = try? JSONSerialization.data(withJSONObject: jsonDict) {
            self.jsonData = data
        } else {
            self.jsonData = Data()
        }

        super.init(jsonDict, options: options)
        if self.options.resource == nil {
            self.options.resource = self
        }
    }

    public static func parse(_ data: Data, options: ManifestoOptions = ManifestoOptions()) throws -> IIIFResource {
        // Parse JSON to determine resource type
        guard let jsonDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw IIIFError.invalidJSON
        }

        let type = jsonDict["type"] as? String ?? jsonDict["@type"] as? String

        // Create appropriate subclass based on type
        switch type {
        case "Manifest", "sc:Manifest":
            return Manifest(data, options: options)
        case "Collection", "sc:Collection":
            return Collection(data, options: options)
        default:
            return IIIFResource(data, options: options)
        }
    }

    // Manifest/Collection specific methods (not in ManifestResource)

    public func getSummary() -> PropertyValue {
        // Try summary first (v3), then description (v2)
        if let summary = __jsonld["summary"] {
            return PropertyValue.parse(summary, options.locale)
        }
        if let description = __jsonld["description"] {
            return PropertyValue.parse(description, options.locale)
        }
        return PropertyValue([], defaultLocale: options.locale)
    }

    public func getDescription() -> PropertyValue {
        // Try description first (v2), then summary (v3)
        if let description = __jsonld["description"] {
            return PropertyValue.parse(description, options.locale)
        }
        if let summary = __jsonld["summary"] {
            return PropertyValue.parse(summary, options.locale)
        }
        return PropertyValue([], defaultLocale: options.locale)
    }

    public func getLogo() -> String? {
        // Try logo property first
        if let logo = __jsonld["logo"] {
            return extractImageURL(from: logo)
        }

        // Try provider property (v3)
        if let provider = __jsonld["provider"] as? [[String: Any]] {
            for p in provider {
                if let logo = p["logo"] {
                    return extractImageURL(from: logo)
                }
            }
        }

        return nil
    }

    private func extractImageURL(from logo: Any) -> String? {
        if let logoString = logo as? String {
            return logoString
        }
        if let logoDict = logo as? [String: Any] {
            return logoDict["id"] as? String ?? logoDict["@id"] as? String
        }
        if let logoArray = logo as? [[String: Any]], let first = logoArray.first {
            return first["id"] as? String ?? first["@id"] as? String
        }
        return nil
    }

    public func getRights() -> String? {
        // v3: rights can be a string or an array
        if let rights = __jsonld["rights"] as? String {
            return rights
        }
        if let rightsArray = __jsonld["rights"] as? [[String: Any]], let first = rightsArray.first {
            return first["id"] as? String
        }

        // v2: license
        if let license = __jsonld["license"] as? String {
            return license
        }
        return nil
    }

    public func getHomepage() -> String? {
        if let homepage = __jsonld["homepage"] {
            if let homepageString = homepage as? String {
                return homepageString
            }
            if let homepageArray = homepage as? [[String: Any]], let first = homepageArray.first {
                return first["@id"] as? String ?? first["id"] as? String
            }
            if let homepageDict = homepage as? [String: Any] {
                return homepageDict["@id"] as? String ?? homepageDict["id"] as? String
            }
        }
        return nil
    }

    public func getLicense() -> String? {
        if let license = __jsonld["license"] {
            return Utils.getLocalizedValue(license, locale: options.locale)
        }
        return nil
    }

    public func getRelated() -> Any? {
        return __jsonld["related"]
    }

    public func getSeeAlso() -> Any? {
        return __jsonld["seeAlso"]
    }

    public func getNavDate() -> Date? {
        if let navDateString = __jsonld["navDate"] as? String {
            let formatter = ISO8601DateFormatter()
            return formatter.date(from: navDateString)
        }
        return nil
    }

    public func getTrackingLabel() -> String {
        if let service = getService(ServiceProfile.TRACKING_EXTENSIONS) {
            return service.__jsonld["trackingLabel"] as? String ?? ""
        }
        return ""
    }

    public func getAttribution() -> PropertyValue {
        if let attribution = __jsonld["attribution"] {
            return PropertyValue.parse(attribution, options.locale)
        }
        return PropertyValue([], defaultLocale: options.locale)
    }

    public override func getRequiredStatement() -> LabelValuePair? {
        if let requiredStatement = super.getRequiredStatement() {
            return requiredStatement
        }
        
        // Fallback to attribution
        let attr = getAttribution()
        if attr.length > 0 {
            let pair = LabelValuePair(defaultLocale: options.locale)
            pair.value = attr
            return pair
        }
        
        return nil
    }

    // Type checking methods inherited from ManifestResource
}

/// Options for parsing and working with IIIF resources
public class ManifestoOptions {
    public var defaultLabel: String
    public var locale: String
    public var pessimisticAccessControl: Bool
    public weak var resource: IIIFResource?

    public init(defaultLabel: String = "-", locale: String = "en-GB", pessimisticAccessControl: Bool = false) {
        self.defaultLabel = defaultLabel
        self.locale = locale
        self.pessimisticAccessControl = pessimisticAccessControl
    }
}

/// Errors that can occur when parsing IIIF resources
public enum IIIFError: Error {
    case invalidJSON
    case unsupportedResourceType
    case networkError(Error)
}
