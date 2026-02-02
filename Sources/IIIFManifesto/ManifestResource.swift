import Foundation

/// Base class for IIIF Manifest resources
/// Equivalent to manifesto.js ManifestResource
public class ManifestResource: JSONLDResource {
    public var options: ManifestoOptions

    public init(_ jsonld: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        self.options = options
        super.init(jsonld)
    }

    // Convenience accessor for jsonDict (backward compatibility)
    internal var jsonDict: [String: Any] {
        return __jsonld
    }

    public func getIIIFResourceType() -> String {
        let type = __jsonld["type"] as? String ?? __jsonld["@type"] as? String ?? ""
        return Utils.normalizeType(type) ?? type
    }

    public func getLabel() -> PropertyValue? {
        guard let labelData = __jsonld["label"] else {
            return nil
        }
        return PropertyValue.parse(labelData, options.locale)
    }

    public func getDefaultLabel() -> String? {
        return getLabel()?.getValue(options.locale)
    }

    public func getMetadata() -> [LabelValuePair] {
        guard let metadataArray = __jsonld["metadata"] as? [[String: Any]] else {
            return []
        }

        return metadataArray.map { item in
            let pair = LabelValuePair(defaultLocale: options.locale)
            pair.parse(item)
            return pair
        }
    }

    public func getService(_ profile: String? = nil) -> Service? {
        guard let service = __jsonld["service"] else {
            return nil
        }

        // Service can be a single object or an array
        if let serviceDict = service as? [String: Any] {
            let svc = Service(serviceDict, options: options)
            if profile == nil || svc.getProfile() == profile {
                return svc
            }
        } else if let serviceArray = service as? [[String: Any]] {
            for serviceDict in serviceArray {
                let svc = Service(serviceDict, options: options)
                if profile == nil || svc.getProfile() == profile {
                    return svc
                }
            }
        }

        return nil
    }

    public func getServices() -> [Service] {
        guard let service = __jsonld["service"] else {
            return []
        }

        var services: [Service] = []

        // Service can be a single object or an array
        if let serviceDict = service as? [String: Any] {
            services.append(Service(serviceDict, options: options))
        } else if let serviceArray = service as? [[String: Any]] {
            for serviceDict in serviceArray {
                services.append(Service(serviceDict, options: options))
            }
        }

        return services
    }

    public func getThumbnail() -> Thumbnail? {
        var thumbnail: Any? = __jsonld["thumbnail"]

        if let thumbnailArray = thumbnail as? [[String: Any]], let first = thumbnailArray.first {
            thumbnail = first
        }

        if let thumbnailDict = thumbnail as? [String: Any] {
            return Thumbnail(thumbnailDict)
        }

        return nil
    }

    public func getThumbnailObject() -> Thumbnail? {
        return getThumbnail()
    }

    public func getRenderings() -> [Rendering] {
        var rendering = __jsonld["rendering"]

        var renderings: [Rendering] = []
        if rendering == nil {
            return renderings
        }

        // coerce to array
        if let renderingDict = rendering as? [String: Any] {
            rendering = [renderingDict]
        }

        if let renderingArray = rendering as? [[String: Any]] {
            for r in renderingArray {
                renderings.append(Rendering(r, options: options))
            }
        }

        return renderings
    }

    public func getRequiredStatement() -> LabelValuePair? {
        guard let requiredStatement = __jsonld["requiredStatement"] as? [String: Any] else {
            return nil
        }

        let pair = LabelValuePair(defaultLocale: options.locale)
        pair.parse(requiredStatement)
        return pair
    }

    public func isAnnotation() -> Bool {
        let type = getIIIFResourceType()
        return type == "Annotation" || type == "oa:Annotation"
    }

    public func isCanvas() -> Bool {
        let type = getIIIFResourceType()
        return type == "Canvas" || type == "sc:Canvas"
    }

    public func isCollection() -> Bool {
        let type = getIIIFResourceType()
        return type == "Collection" || type == "sc:Collection"
    }

    public func isManifest() -> Bool {
        let type = getIIIFResourceType()
        return type == "Manifest" || type == "sc:Manifest"
    }

    public func isRange() -> Bool {
        let type = getIIIFResourceType()
        return type == "Range" || type == "sc:Range"
    }

    public func isSequence() -> Bool {
        let type = getIIIFResourceType()
        return type == "Sequence" || type == "sc:Sequence"
    }

    public func getViewingDirection() -> String? {
        return __jsonld["viewingDirection"] as? String
    }

    public func getViewingHint() -> String? {
        let hint = __jsonld["viewingHint"]
        if let hintString = hint as? String {
            return hintString
        } else if let hintArray = hint as? [String], let first = hintArray.first {
            return first
        }
        return nil
    }

    public func getBehavior() -> String? {
        let behavior = __jsonld["behavior"]
        if let behaviorString = behavior as? String {
            return behaviorString
        } else if let behaviorArray = behavior as? [String], let first = behaviorArray.first {
            return first
        }
        return nil
    }

    public func isPagingEnabled() -> Bool {
        if getViewingHint() == ViewingHint.paged.rawValue {
            return true
        }
        if getBehavior() == Behavior.paged.rawValue {
            return true
        }
        return false
    }

    public func getId() -> String? {
        return __jsonld["id"] as? String ?? __jsonld["@id"] as? String
    }
}