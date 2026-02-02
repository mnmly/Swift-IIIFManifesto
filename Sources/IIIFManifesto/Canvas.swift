import Foundation
import CoreGraphics

/// Represents a Canvas in IIIF Presentation API
public class Canvas: ManifestResource {
    public override var id: String? {
        return getId()
    }

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    // Convenience initializer for backward compatibility
    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getWidth() -> Int? {
        return __jsonld["width"] as? Int
    }

    public func getHeight() -> Int? {
        return __jsonld["height"] as? Int
    }

    public func getContent() -> [Annotation] {
        var content: [Annotation] = []

        // v3: items or content contains annotation pages
        let items = __jsonld["items"] ?? __jsonld["content"]

        guard let itemsArray = items as? [[String: Any]], !itemsArray.isEmpty else {
            return content
        }

        let annotationPage = AnnotationPage(itemsArray[0], options: options)
        let annotations = annotationPage.getAnnotations()

        for annotation in annotations {
            content.append(annotation)
        }

        return content
    }

    public func getImages() -> [Annotation] {
        // v2: images property
        if let images = __jsonld["images"] as? [[String: Any]] {
            return images.map { Annotation($0, options: options) }
        }

        return []
    }

    // getLabel() and getMetadata() are now inherited from ManifestResource

    public override func getDefaultLabel() -> String? {
        return getLabel()?.getValue()
    }

    public func getAnnotations() -> [AnnotationPage] {
        guard let annotations = __jsonld["annotations"] as? [[String: Any]] else {
            return []
        }
        return annotations.map { AnnotationPage($0) }
    }

    public func getIndex() -> Int {
        return __jsonld["index"] as? Int ?? 0
    }

    public func getDuration() -> Double? {
        if let duration = __jsonld["duration"] as? Double {
            return duration
        }
        if let duration = __jsonld["duration"] as? Int {
            return Double(duration)
        }
        return nil
    }


    public func getCanonicalImageUri(w: Int? = nil) -> String? {
        var id: String? = nil
        let region = "full"
        let rotation = 0
        var quality = "default"
        var width = w
        
        // Presentation 2.0
        let images = getImages()
        if !images.isEmpty {
            let firstImage = images[0]
            let resource = firstImage.getResource()
            let services = resource.getServices()
            
            if width == nil {
                width = resource.getWidth()
            }
            
            let service = services.first { s in
                Utils.isImageProfile(s.getProfile() ?? "") ||
                Utils.isImageServiceType(s.getIIIFResourceType())
            }
            
            if let service = service {
                id = service.getId()
                if let profile = service.getProfile() {
                    quality = Utils.getImageQuality(profile)
                }
            } else if width == resource.getWidth() {
                return resource.getId()
            }
        }
        
        // Presentation 3.0
        if id == nil {
            let content = getContent()
            if !content.isEmpty {
                let firstImage = content[0]
                let body = firstImage.getBody()
                if !body.isEmpty {
                    let anno = body[0]
                    let services = anno.getServices()
                    
                    if width == nil {
                        width = anno.getWidth()
                    }
                    
                    let service = services.first { s in
                        Utils.isImageServiceType(s.getIIIFResourceType())
                    }
                    
                    if let service = service {
                        id = service.getId()
                        if let profile = service.getProfile() {
                            quality = Utils.getImageQuality(profile)
                        }
                    } else if width == anno.getWidth() {
                        return anno.getId()
                    }
                }
            }
        }
        
        if id == nil {
            return getThumbnail()?.getId()
        }
        
        guard var baseId = id else { return nil }
        if baseId.hasSuffix("/") {
            baseId = String(baseId.dropLast())
        }
        
        let size = width != nil ? "\(width!)," : "full"
        return "\(baseId)/\(region)/\(size)/\(rotation)/\(quality).jpg"
    }

    public func getMaxDimensions() -> CGSize? {
        // In a real implementation this might check service profile maxWidth/maxHeight
        // For now returning basic width/height
        if let w = getWidth(), let h = getHeight() {
            return CGSize(width: w, height: h)
        }
        return nil
    }

    public var aspectRatio: Double {
        guard let w = getWidth(), let h = getHeight(), h != 0 else { return 1.0 }
        return Double(w) / Double(h)
    }

    public var imageResources: [ManifestResource] {
        var resources: [ManifestResource] = []
        
        // v2
        for image in getImages() {
            resources.append(image.getResource())
        }
        
        // v3
        for anno in getContent() {
            resources.append(contentsOf: anno.getBody())
        }
        
        return resources
    }

    public var resourceAnnotations: [Annotation] {
        var annos = getImages()
        annos.append(contentsOf: getContent())
        return annos
    }
}
