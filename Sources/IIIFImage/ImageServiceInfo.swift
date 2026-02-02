import Foundation

/// Represents the response from an IIIF Image Service's info.json endpoint.
/// Supports both Image API v2 and v3.
public struct ImageServiceInfo: Codable {
    public let context: String?
    public let id: String
    public let type: String?
    public let protocolUrl: String?
    public let width: Int
    public let height: Int
    public let profile: Profile?
    public let sizes: [Size]?
    public let tiles: [Tile]?
    public let extraFormats: [String]?
    public let preferredFormats: [String]?
    public let extraQualities: [String]?
    public let extraFeatures: [String]?

    public enum CodingKeys: String, CodingKey {
        case context = "@context"
        case id = "id"
        case atId = "@id"
        case type = "type"
        case protocolUrl = "protocol"
        case width = "width"
        case height = "height"
        case profile = "profile"
        case sizes = "sizes"
        case tiles = "tiles"
        case extraFormats = "extraFormats"
        case preferredFormats = "preferredFormats"
        case extraQualities = "extraQualities"
        case extraFeatures = "extraFeatures"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        context = try container.decodeIfPresent(String.self, forKey: .context)
        
        // Handle id vs @id
        if let idVal = try container.decodeIfPresent(String.self, forKey: .id) {
            id = idVal.hasSuffix("/") ? String(idVal.dropLast()) : idVal
        } else if let atIdVal = try container.decodeIfPresent(String.self, forKey: .atId) {
            id = atIdVal.hasSuffix("/") ? String(atIdVal.dropLast()) : atIdVal
        } else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container, debugDescription: "Missing both 'id' and '@id'")
        }
        
        type = try container.decodeIfPresent(String.self, forKey: .type)
        protocolUrl = try container.decodeIfPresent(String.self, forKey: .protocolUrl)
        width = try container.decode(Int.self, forKey: .width)
        height = try container.decode(Int.self, forKey: .height)
        profile = try container.decodeIfPresent(Profile.self, forKey: .profile)
        sizes = try container.decodeIfPresent([Size].self, forKey: .sizes)
        tiles = try container.decodeIfPresent([Tile].self, forKey: .tiles)
        extraFormats = try container.decodeIfPresent([String].self, forKey: .extraFormats)
        preferredFormats = try container.decodeIfPresent([String].self, forKey: .preferredFormats)
        extraQualities = try container.decodeIfPresent([String].self, forKey: .extraQualities)
        extraFeatures = try container.decodeIfPresent([String].self, forKey: .extraFeatures)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(context, forKey: .context)
        
        // Encode as 'id' by default for v3 compatibility, but we could make this smarter
        try container.encode(id, forKey: .id)
        
        try container.encodeIfPresent(type, forKey: .type)
        try container.encodeIfPresent(protocolUrl, forKey: .protocolUrl)
        try container.encode(width, forKey: .width)
        try container.encode(height, forKey: .height)
        try container.encodeIfPresent(profile, forKey: .profile)
        try container.encodeIfPresent(sizes, forKey: .sizes)
        try container.encodeIfPresent(tiles, forKey: .tiles)
        try container.encodeIfPresent(extraFormats, forKey: .extraFormats)
        try container.encodeIfPresent(preferredFormats, forKey: .preferredFormats)
        try container.encodeIfPresent(extraQualities, forKey: .extraQualities)
        try container.encodeIfPresent(extraFeatures, forKey: .extraFeatures)
    }

    public struct Size: Codable {
        public let width: Int
        public let height: Int
        
        public init(width: Int, height: Int) {
            self.width = width
            self.height = height
        }
    }

    public struct Tile: Codable {
        public let width: Int
        public let height: Int?
        public let scaleFactors: [Int]
        
        public init(width: Int, height: Int? = nil, scaleFactors: [Int]) {
            self.width = width
            self.height = height
            self.scaleFactors = scaleFactors
        }
    }

    /// Profile can be a string (v3) or an array where the first element is compliance level (v2)
    public enum Profile: Codable {
        case string(String)
        case array([AnyCodable])

        public init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let str = try? container.decode(String.self) {
                self = .string(str)
            } else if let arr = try? container.decode([AnyCodable].self) {
                self = .array(arr)
            } else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Profile must be a String or an Array")
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            switch self {
            case .string(let str):
                try container.encode(str)
            case .array(let arr):
                try container.encode(arr)
            }
        }
    }
    
    public struct TileGridInfo: Hashable, Sendable {
        public let scaleFactor: Int
        public let columns: Int
        public let rows: Int
        public let tileWidth: Int
        public let tileHeight: Int
        public let totalPixelWidth: Int
        public let totalPixelHeight: Int
        
        public init(scaleFactor: Int, columns: Int, rows: Int, tileWidth: Int, tileHeight: Int, totalPixelWidth: Int, totalPixelHeight: Int) {
            self.scaleFactor = scaleFactor
            self.columns = columns
            self.rows = rows
            self.tileWidth = tileWidth
            self.tileHeight = tileHeight
            self.totalPixelWidth = totalPixelWidth
            self.totalPixelHeight = totalPixelHeight
        }
        
        public var tileCount: Int {
            return columns * rows
        }
        
        /// Get the normalized UV bounds for a tile (0-1 range)
        public func normalizedBounds(for tile: TileCoordinate) -> (minU: Float, minV: Float, maxU: Float, maxV: Float) {
            // IIIF Row 0/Col 0 is at the top-left.
            // RealityKit UV origin (0,0) is at the bottom-left.
            // If the front face is mirrored, we might need to flip the U axis as well.
            
            let uStart = Float(tile.column * tileWidth) / Float(totalPixelWidth)
            let uEnd = Float(min((tile.column + 1) * tileWidth, totalPixelWidth)) / Float(totalPixelWidth)
            
            let vStart = Float(tile.row * tileHeight) / Float(totalPixelHeight)
            let vEnd = Float(min((tile.row + 1) * tileHeight, totalPixelHeight)) / Float(totalPixelHeight)
            
            // Flip both axes to match RealityKit's front-face orientation if mirrored
            let minU = 1.0 - uEnd
            let maxU = 1.0 - uStart
            let minV = 1.0 - vEnd
            let maxV = 1.0 - vStart
            
            return (minU, minV, maxU, maxV)
        }
        
        /// Check if a tile coordinate is valid for this grid
        public func isValid(_ tile: TileCoordinate) -> Bool {
            tile.column >= 0 && tile.column < columns &&
            tile.row >= 0 && tile.row < rows &&
            tile.scaleFactor == scaleFactor
        }
    }

    public struct TileCoordinate: Hashable, Sendable {
        public let column: Int
        public let row: Int
        public let scaleFactor: Int
        
        public init(column: Int, row: Int, scaleFactor: Int) {
            self.column = column
            self.row = row
            self.scaleFactor = scaleFactor
        }
    }

    public enum ImageFormat: String, Codable, Sendable {
        case jpg = "jpg"
        case png = "png"
        case tif = "tif"
        case gif = "gif"
        case jp2 = "jp2"
        case pdf = "pdf"
        case webp = "webp"
    }

    public var aspectRatio: Float {
        return Float(width) / Float(height)
    }
}

extension ImageServiceInfo {
    
    /// Constructs a specific tile URL for a given grid position.
    public func tileURL(column: Int, row: Int, scaleFactor: Int, format: ImageFormat? = nil) -> URL? {
        // Ensure the scale factor is valid per the manifest
        guard let tile = tiles?.first,
              tile.scaleFactors.contains(scaleFactor) else { return nil }
        
        let tileW = tile.width
        let tileH = tile.height ?? tile.width
        
        // Calculate the Region (native pixels)
        let x = column * tileW * scaleFactor
        let y = row * tileH * scaleFactor
        
        // 1. Boundary check
        if x >= width || y >= height { return nil }
        
        // 2. Constraints to prevent requesting outside image bounds
        let w = min(tileW * scaleFactor, width - x)
        let h = min(tileH * scaleFactor, height - y)
        
        // 3. Proportional Size calculation - Using integer arithmetic to avoid floating point issues
        // We use (w + sf - 1) / sf to perform a ceiling division, which matches the working examples
        let displayW = (w + scaleFactor - 1) / scaleFactor
        let displayH = (h + scaleFactor - 1) / scaleFactor
        
        let regionStr = "\(x),\(y),\(w),\(h)"
        let sizeStr = "\(displayW),\(displayH)" 
        
        // Determine format: use provided, then preferred, then default to .jpg
        let finalFormat: ImageFormat = format ?? 
            preferredFormats?.compactMap({ ImageFormat(rawValue: $0) }).first ?? 
            .jpg
        
        let urlString = "\(id)/\(regionStr)/\(sizeStr)/0/default.\(finalFormat.rawValue)"
        return URL(string: urlString)
    }
    
    /// Get grid info for a specific scale factor
    public func gridInfo(for scaleFactor: Int) -> TileGridInfo? {
        guard let tile = tiles?.first,
              tile.scaleFactors.contains(scaleFactor) else { return nil }
        
        let tileW = tile.width
        let tileH = tile.height ?? tile.width
        
        // Image dimensions at this scale
        let scaledWidth = width / scaleFactor
        let scaledHeight = height / scaleFactor
        
        // Number of tiles needed (ceiling division)
        let columns = (scaledWidth + tileW - 1) / tileW
        let rows = (scaledHeight + tileH - 1) / tileH
        
        return TileGridInfo(
            scaleFactor: scaleFactor,
            columns: columns,
            rows: rows,
            tileWidth: tileW,
            tileHeight: tileH,
            totalPixelWidth: scaledWidth,
            totalPixelHeight: scaledHeight
        )
    }
    
    /// All scale factors available, sorted coarsest (highest) to finest (lowest)
    public var availableScaleFactors: [Int] {
        tiles?.first?.scaleFactors.sorted(by: >) ?? []
    }
    
    /// All tile coordinates for a given scale factor
    public func allTiles(for scaleFactor: Int) -> [TileCoordinate] {
        guard let grid = gridInfo(for: scaleFactor) else { return [] }
        
        var tiles: [TileCoordinate] = []
        tiles.reserveCapacity(grid.tileCount)
        
        for row in 0..<grid.rows {
            for col in 0..<grid.columns {
                tiles.append(TileCoordinate(
                    column: col,
                    row: row,
                    scaleFactor: scaleFactor
                ))
            }
        }
        return tiles
    }
    
    /// Get the finest (most detailed) scale factor available
    public var finestScaleFactor: Int {
        tiles?.first?.scaleFactors.min() ?? 1
    }
    
    /// Get the coarsest (least detailed) scale factor available
    public var coarsestScaleFactor: Int {
        tiles?.first?.scaleFactors.max() ?? 32
    }
    
    /// Calculate which scale factor is appropriate for a given display size
    /// - Parameter displayPixels: The number of pixels the image will be displayed at (max dimension)
    /// - Returns: The optimal scale factor
    public func optimalScaleFactor(forDisplaySize displayPixels: Int) -> Int {
        let scaleFactors = availableScaleFactors
        
        // We want the largest scale factor (coarsest level) where scaledSize >= displayPixels
        // (i.e., we have enough pixels to fill the display without overkill)
        for sf in scaleFactors { // Iterate from coarsest to finest
            let scaledSize = max(width, height) / sf
            if scaledSize >= displayPixels {
                return sf
            }
        }
        
        // Return finest available if display needs more than we have
        return scaleFactors.last ?? 1
    }
}

// MARK: - Tile Statistics

extension ImageServiceInfo {
    
    /// Get statistics about tile counts at each LOD level
    public var tileStatistics: [(scaleFactor: Int, columns: Int, rows: Int, total: Int)] {
        availableScaleFactors.compactMap { sf in
            guard let grid = gridInfo(for: sf) else { return nil }
            return (sf, grid.columns, grid.rows, grid.tileCount)
        }
    }
    
    /// Print a summary of the tile pyramid
    public func printPyramidSummary() {
        print("IIIF Image Pyramid Summary")
        print("==========================")
        print("Full size: \(width) × \(height)")
        print("Tile size: \(tiles?.first?.width ?? 0) × \(tiles?.first?.height ?? tiles?.first?.width ?? 0)")
        print("")
        print("LOD Levels:")
        
        for (index, stats) in tileStatistics.enumerated() {
            let scaledW = width / stats.scaleFactor
            let scaledH = height / stats.scaleFactor
            print("  LOD \(index): scaleFactor=\(stats.scaleFactor), " +
                  "size=\(scaledW)×\(scaledH), " +
                  "tiles=\(stats.columns)×\(stats.rows) (\(stats.total) total)")
        }
    }
}

/// Helper to handle heterogenous arrays in JSON (like v2 profiles)
public enum AnyCodable: Codable {
    case string(String)
    case dictionary([String: AnyCodable])
    case array([AnyCodable])
    case int(Int)
    case double(Double)
    case bool(Bool)
    case nilValue

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let str = try? container.decode(String.self) {
            self = .string(str)
        } else if let int = try? container.decode(Int.self) {
            self = .int(int)
        } else if let double = try? container.decode(Double.self) {
            self = .double(double)
        } else if let bool = try? container.decode(Bool.self) {
            self = .bool(bool)
        } else if let array = try? container.decode([AnyCodable].self) {
            self = .array(array)
        } else if let dict = try? container.decode([String: AnyCodable].self) {
            self = .dictionary(dict)
        } else {
            self = .nilValue
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let str): try container.encode(str)
        case .int(let int): try container.encode(int)
        case .double(let double): try container.encode(double)
        case .bool(let bool): try container.encode(bool)
        case .array(let arr): try container.encode(arr)
        case .dictionary(let dict): try container.encode(dict)
        case .nilValue: try container.encodeNil()
        }
    }
}
