import Foundation

/// Represents a Sequence in IIIF Presentation API 2.x
public class Sequence: ManifestResource {
    

    public override init(_ jsonDict: [String: Any], options: ManifestoOptions = ManifestoOptions()) {
        super.init(jsonDict, options: options)
    }

    public convenience init(_ data: [String: Any]) {
        self.init(data, options: ManifestoOptions())
    }

    public func getCanvases() -> [Canvas] {
        // v2: canvases property
        if let canvases = __jsonld["canvases"] as? [[String: Any]] {
            return canvases.enumerated().map { i, data in
                let canvas = Canvas(data, options: options)
                // Set index on the jsonld for getIndex()
                var dict = data
                dict["index"] = i
                return Canvas(dict, options: options)
            }
        }

        // v3: items property
        if let items = __jsonld["items"] as? [[String: Any]] {
            return items.enumerated().map { i, data in
                var dict = data
                dict["index"] = i
                return Canvas(dict, options: options)
            }
        }

        return []
    }

    public func getTotalCanvases() -> Int {
        return getCanvases().count
    }

    public func getCanvasByIndex(_ index: Int) -> Canvas? {
        let canvases = getCanvases()
        guard index >= 0 && index < canvases.count else {
            return nil
        }
        return canvases[index]
    }

    public func getCanvasById(_ id: String) -> Canvas? {
        let normalizedId = Utils.normalizeUrl(id)
        return getCanvases().first { canvas in
            if let canvasId = canvas.getId() {
                return Utils.normalizeUrl(canvasId) == normalizedId
            }
            return false
        }
    }

    public func getCanvasIndexById(_ id: String) -> Int? {
        let normalizedId = Utils.normalizeUrl(id)
        return getCanvases().firstIndex { canvas in
            if let canvasId = canvas.getId() {
                return Utils.normalizeUrl(canvasId) == normalizedId
            }
            return false
        }
    }

    public func getCanvasIndexByLabel(_ label: String, foliated: Bool = false) -> Int {
        let trimmedLabel = label.trimmingCharacters(in: .whitespaces)
        var targetLabel = trimmedLabel

        if let number = Int(trimmedLabel) {
            targetLabel = String(number) // trim preceding zeros
            if foliated { targetLabel += "r" }
        }

        let canvases = getCanvases()
        for (i, canvas) in canvases.enumerated() {
            if canvas.getLabel()?.getValue(options.locale) == targetLabel {
                return i
            }

            // check for double-page spreads e.g. 100-101
            let pattern = "(\\d+)\\D+(\\d+)"
            if let regex = try? NSRegularExpression(pattern: pattern),
               let match = regex.firstMatch(in: targetLabel, range: NSRange(targetLabel.startIndex..., in: targetLabel)) {
                let p1 = (targetLabel as NSString).substring(with: match.range(at: 1))
                let p2 = (targetLabel as NSString).substring(with: match.range(at: 2))
                
                let rangePattern = "^\(p1)\\D+\(p2)$"
                if let rangeRegex = try? NSRegularExpression(pattern: rangePattern) {
                    let canvasLabel = canvas.getLabel()?.getValue(options.locale) ?? ""
                    if rangeRegex.firstMatch(in: canvasLabel, range: NSRange(canvasLabel.startIndex..., in: canvasLabel)) != nil {
                        return i
                    }
                }
            }
        }

        return -1
    }

    public func getPagedIndices(_ canvasIndex: Int, pagingEnabled: Bool = true) -> [Int] {
        var indices: [Int] = []

        if !pagingEnabled {
            indices.append(canvasIndex)
        } else {
            if canvasIndex == 0 || canvasIndex == getTotalCanvases() - 1 {
                indices = [canvasIndex]
            } else if canvasIndex % 2 != 0 {
                indices = [canvasIndex, canvasIndex + 1]
            } else {
                indices = [canvasIndex - 1, canvasIndex]
            }

            if getViewingDirection() == ViewingDirection.rightToLeft.rawValue {
                indices.reverse()
            }
        }

        return indices
    }

    public func getNextPageIndex(_ canvasIndex: Int, pagingEnabled: Bool = true) -> Int {
        let index: Int
        if pagingEnabled {
            let indices = getPagedIndices(canvasIndex)
            if getViewingDirection() == ViewingDirection.rightToLeft.rawValue {
                index = indices[0] + 1
            } else {
                index = indices[indices.count - 1] + 1
            }
        } else {
            index = canvasIndex + 1
        }

        if index >= getTotalCanvases() {
            return -1
        }
        return index
    }

    public func getPrevPageIndex(_ canvasIndex: Int, pagingEnabled: Bool = true) -> Int {
        let index: Int
        if pagingEnabled {
            let indices = getPagedIndices(canvasIndex)
            if getViewingDirection() == ViewingDirection.rightToLeft.rawValue {
                index = indices[indices.count - 1] - 1
            } else {
                index = indices[0] - 1
            }
        } else {
            index = canvasIndex - 1
        }

        if index < 0 {
            return -1
        }
        return index
    }

    public func getStartCanvasIndex() -> Int {
        if let startCanvas = __jsonld["startCanvas"] as? String {
            if let index = getCanvasIndexById(startCanvas) {
                return index
            }
        }
        return 0
    }

    public func getThumbnail() -> String? {
        if let thumbnail = __jsonld["thumbnail"] {
            return extractThumbnailURL(from: thumbnail)
        }
        return nil
    }

    public func getThumbnails() -> [Thumbnail] {
        let canvases = getCanvases()
        var thumbnails: [Thumbnail] = []

        for canvas in canvases {
            if let thumbnail = canvas.getThumbnailObject() {
                thumbnails.append(thumbnail)
            }
        }

        return thumbnails
    }

    private func extractThumbnailURL(from thumbnail: Any) -> String? {
        if let thumbnailString = thumbnail as? String {
            return thumbnailString
        }
        if let thumbnailDict = thumbnail as? [String: Any] {
            return thumbnailDict["id"] as? String ?? thumbnailDict["@id"] as? String
        }
        if let thumbnailArray = thumbnail as? [[String: Any]], let first = thumbnailArray.first {
            return first["id"] as? String ?? first["@id"] as? String
        }
        return nil
    }
}
