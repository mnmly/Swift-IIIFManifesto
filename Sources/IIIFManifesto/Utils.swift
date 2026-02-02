import Foundation

/// Utility functions for working with IIIF resources
public enum Utils {

    /// Load a manifest from a URL
    public static func loadManifest(_ url: String) async throws -> Data {
        guard let urlObj = URL(string: url) else {
            throw IIIFError.invalidJSON
        }

        let (data, _) = try await URLSession.shared.data(from: urlObj)
        return data
    }

    /// Parse manifest data into an IIIFResource
    public static func parseManifest(_ data: Data, options: ManifestoOptions = ManifestoOptions()) throws -> IIIFResource {
        return try IIIFResource.parse(data, options: options)
    }

    /// Normalize a type string
    public static func normalizeType(_ type: String?) -> String? {
        guard let type = type else {
            return nil
        }

        // Remove namespace prefix if present
        if let colonIndex = type.firstIndex(of: ":") {
            let index = type.index(after: colonIndex)
            return String(type[index...])
        }

        return type
    }

    /// Get localized value
    public static func getLocalizedValue(_ value: Any?, locale: String = "en-GB") -> String? {
        return PropertyValue.parse(value, locale).getValue()
    }

    /// Get the base locale without region (e.g., "en-US" -> "en")
    public static func getInexactLocale(_ locale: String) -> String {
        if let hyphenIndex = locale.firstIndex(of: "-") {
            return String(locale[..<hyphenIndex])
        }
        return locale
    }

    /// Get media type from a string
    public static func getMediaType(_ type: String) -> String {
        let lower = type.lowercased()
        if let semicolonIndex = lower.firstIndex(of: ";") {
            return String(lower[..<semicolonIndex]).trimmingCharacters(in: .whitespaces)
        }
        return lower.trimmingCharacters(in: .whitespaces)
    }

    /// Get image quality based on service profile
    public static func getImageQuality(_ profile: String) -> String {
        if profile == ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_2 ||
           profile == ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_2 ||
           profile == ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_2 ||
           profile == ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_2 ||
           profile == ServiceProfile.IMAGE_1_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_1_PROFILE_LEVEL_1 ||
           profile == ServiceProfile.IMAGE_1_LEVEL_2 ||
           profile == ServiceProfile.IMAGE_1_PROFILE_LEVEL_2 {
            return "native"
        }

        return "default"
    }

    /// Normalize a URL by removing protocol and fragment
    public static func normalizeUrl(_ url: String) -> String {
        var normalized = url
        if let range = normalized.range(of: "://") {
            normalized = String(normalized[range.lowerBound...])
        }
        
        if let hashIndex = normalized.firstIndex(of: "#") {
            normalized = String(normalized[..<hashIndex])
        }
        
        return normalized
    }

    /// Check if two URLs match when normalized
    public static func normalizedUrlsMatch(_ url1: String, _ url2: String) -> Bool {
        return normalizeUrl(url1) == normalizeUrl(url2)
    }

    /// Check if a profile is an image profile
    public static func isImageProfile(_ profile: String) -> Bool {
        return normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_2)
    }

    /// Check if a type is an image service type
    public static func isImageServiceType(_ type: String?) -> Bool {
        guard let type = type else { return false }
        let lower = type.lowercased()
        return lower == ServiceType.IMAGE_SERVICE_2.lowercased() ||
               lower == ServiceType.IMAGE_SERVICE_3.lowercased()
    }

    /// Check if a profile is a Level 0 image profile
    public static func isLevel0ImageProfile(_ profile: String) -> Bool {
        return normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_0) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_0)
    }

    /// Check if a profile is a Level 1 image profile
    public static func isLevel1ImageProfile(_ profile: String) -> Bool {
        return normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_1) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_1)
    }

    /// Check if a profile is a Level 2 image profile
    public static func isLevel2ImageProfile(_ profile: String) -> Bool {
        return normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_COMPLIANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_COMPLIANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_0_CONFORMANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_CONFORMANCE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_1_PROFILE_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_LEVEL_2) ||
               normalizedUrlsMatch(profile, ServiceProfile.IMAGE_2_PROFILE_LEVEL_2)
    }

    /// Generate IDs for a tree of nodes
    public static func generateTreeNodeIds(_ treeNode: TreeNode, index: Int = 0) {
        let id: String
        if let parent = treeNode.parent, let parentId = parent.id {
            id = "\(parentId)-\(index)"
        } else {
            id = "0"
        }
        treeNode.id = id

        for (i, child) in treeNode.children.enumerated() {
            generateTreeNodeIds(child, index: i)
        }
    }

    /// Get temporal component from a target string (e.g. #t=1,100)
    public static func getTemporalComponent(_ target: String) -> [Double]? {
        let pattern = "t=([^&]+)"
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: target, range: NSRange(target.startIndex..., in: target)) else {
            return nil
        }
        
        let nsRange = match.range(at: 1)
        if let range = Swift.Range(nsRange, in: target) {
            let t = String(target[range])
            return t.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: CharacterSet.whitespaces)) }
        }
        return nil
    }

    /// Get a service by profile
    public static func getService(_ resource: ManifestResource, profile: String) -> Service? {
        let services = getServices(resource)
        return services.first { $0.getProfile() == profile }
    }

    /// Get services for a resource
    public static func getServices(_ resource: ManifestResource) -> [Service] {
        var services: [Service] = []

        // Resources can reference services on the manifest options
        // This mirrors the logic in manifesto.js
        if let rootResource = resource.options.resource, rootResource !== resource {
            services.append(contentsOf: getServices(rootResource))
        }

        let json = resource.__jsonld
        let serviceData = json["service"] ?? json["services"]

        if let dict = serviceData as? [String: Any] {
            services.append(Service(dict, options: resource.options))
        } else if let array = serviceData as? [[String: Any]] {
            for dict in array {
                services.append(Service(dict, options: resource.options))
            }
        }

        return services
    }

    /// Recursively find a JSON-LD object by key and value
    public static func traverseAndFind(_ object: Any, k: String, v: String) -> [String: Any]? {
        if let dict = object as? [String: Any] {
            if let val = dict[k] as? String, val == v {
                return dict
            }

            for key in dict.keys {
                if let sub = dict[key], let found = traverseAndFind(sub, k: k, v: v) {
                    return found
                }
            }
        } else if let array = object as? [Any] {
            for item in array {
                if let found = traverseAndFind(item, k: k, v: v) {
                    return found
                }
            }
        }
        return nil
    }

    /// Get a resource by its ID using tree traversal
    public static func getResourceById(_ parentResource: ManifestResource, id: String) -> [String: Any]? {
        return traverseAndFind(parentResource.__jsonld, k: "@id", v: id) ?? traverseAndFind(parentResource.__jsonld, k: "id", v: id)
    }
}
