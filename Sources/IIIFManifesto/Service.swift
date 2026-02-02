import Foundation
import IIIFImage

/// Represents a Service in IIIF
public class Service: ManifestResource {
    

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getProfile() -> String? {
        // Profile can be a string or an array
        var profile = __jsonld["profile"]
        
        if profile == nil {
            profile = __jsonld["dcterms:conformsTo"]
        }

        if let profileString = profile as? String {
            return profileString
        }
        if let profileArray = profile as? [Any], let first = profileArray.first as? String {
            return first
        }
        return nil
    }

    public func getConfirmLabel() -> String? {
        return Utils.getLocalizedValue(__jsonld["confirmLabel"], locale: options.locale)
    }

    public func getDescription() -> String? {
        return Utils.getLocalizedValue(__jsonld["description"], locale: options.locale)
    }

    public func getFailureDescription() -> String? {
        return Utils.getLocalizedValue(__jsonld["failureDescription"], locale: options.locale)
    }

    public func getFailureHeader() -> String? {
        return Utils.getLocalizedValue(__jsonld["failureHeader"], locale: options.locale)
    }

    public func getHeader() -> String? {
        return Utils.getLocalizedValue(__jsonld["header"], locale: options.locale)
    }

    public func getServiceLabel() -> String? {
        return Utils.getLocalizedValue(__jsonld["label"], locale: options.locale)
    }

    public func getInfoUri() -> String {
        guard let id = getId() else { return "" }
        var infoUri = id

        if !infoUri.hasSuffix("/") {
            infoUri += "/"
        }

        infoUri += "info.json"

        return infoUri
    }

    /// Fetch and decode the Image Service info.json
    public func fetchInfo() async throws -> ImageServiceInfo {
        let uri = getInfoUri()
        let data = try await Utils.loadManifest(uri)
        return try JSONDecoder().decode(ImageServiceInfo.self, from: data)
    }

    public func getContext() -> String? {
        if let context = __jsonld["@context"] as? String {
            return context
        }
        if let contextArray = __jsonld["@context"] as? [String], let first = contextArray.first {
            return first
        }
        return nil
    }
}
