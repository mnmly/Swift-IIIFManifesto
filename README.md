# Swift IIIFManifesto

A comprehensive Swift implementation of IIIF (International Image Interoperability Framework) APIs, providing tools for working with both Presentation API (manifests, collections) and Image API (tiled images, info.json). The Presentation API component is ported from the TypeScript/JavaScript [manifesto.js](https://github.com/IIIF-Commons/manifesto).

[![Swift](https://img.shields.io/badge/Swift-6.0+-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/platform-macOS%2015%2B-lightgrey.svg)](https://www.apple.com/macos/)
[![Tests](https://img.shields.io/badge/tests-116%20passing-brightgreen.svg)](Tests/)

## Overview

This package contains **two separate libraries**:

- **IIIFManifesto**: Work with IIIF Presentation API manifests and collections. Parse, navigate, and extract information from IIIF resources including manifests, collections, canvases, sequences, and ranges.

- **IIIFImage**: Work with IIIF Image API services. Parse info.json responses, generate tile URLs, calculate optimal scale factors, and build tiled image viewers with LOD (Level of Detail) support.

## Features

### IIIFManifesto (Presentation API)

- **Full IIIF Support**: Compatible with IIIF Presentation API v2 and v3
- **Resource Types**: Manifests, Collections, Canvases, Sequences, Ranges, Annotations, Services, Thumbnails
- **Multilingual**: Complete support for language maps and localized properties
- **Navigation**: Advanced paging logic with RTL support, structural ranges, and table of contents
- **Type-Safe**: Leverages Swift's type system for safer IIIF manipulation
- **Production Ready**: 105/105 test cases passing

### IIIFImage (Image API)

- **Image API Support**: Compatible with IIIF Image API v2 and v3
- **Tile Generation**: Calculate and generate tile URLs for pyramidal images
- **LOD Management**: Multi-resolution tile pyramid support with optimal scale factor selection
- **Grid Calculations**: Automatic tile grid computation for any scale factor
- **Flexible Formats**: Support for JPEG, PNG, WebP, and other IIIF formats
- **Statistics**: Built-in tile pyramid analysis and reporting

## Requirements

- Swift 6.0 or later
- macOS 15.0 or later (for Swift Testing framework)

## Installation

### Swift Package Manager

Add the following to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/mnmly/Swift-IIIFManifesto.git", from: "1.0.0")
]
```

Then add the libraries you need to your target dependencies:

```swift
.target(
    name: "YourTarget",
    dependencies: [
        "IIIFManifesto",  // For Presentation API
        "IIIFImage"       // For Image API (optional)
    ]
)
```

You can use either library independently or both together.

## Usage

### IIIFManifesto - Presentation API

#### Loading a Manifest

```swift
import IIIFManifesto

// Parse a manifest from JSON data
let jsonData = // ... your IIIF manifest JSON
let json = try JSONSerialization.jsonObject(with: jsonData) as! [String: Any]
let manifest = Manifest(json)

// Get basic information
let label = manifest.getLabel()
let description = manifest.getDescription()
let metadata = manifest.getMetadata()
```

#### Working with Canvases

```swift
// Get all canvases
let sequence = manifest.getSequenceByIndex(0)
let canvases = sequence?.getCanvases() ?? []

// Get a specific canvas
if let canvas = sequence?.getCanvasByIndex(0) {
    let label = canvas.getLabel()
    let width = canvas.getWidth()
    let height = canvas.getHeight()

    // Get the canonical image URI
    if let imageUri = canvas.getCanonicalImageUri(width: 1000) {
        print("Image URL: \(imageUri)")
    }
}
```

#### Sequence Paging

```swift
if let sequence = manifest.getSequenceByIndex(0) {
    // Get paged indices (e.g., for double-page spread)
    let indices = sequence.getPagedIndices(canvasIndex: 0)

    // Navigate pages
    if let nextPage = sequence.getNextPageIndex(canvasIndex: 0) {
        print("Next page: \(nextPage)")
    }

    // Find canvas by label
    if let index = sequence.getCanvasIndexByLabel(label: "Page 42") {
        print("Found at index: \(index)")
    }
}
```

#### Working with Collections

```swift
let collection = Collection(json)

// Get all manifests
let manifests = collection.getManifests()

// Get nested collections
let collections = collection.getCollections()

// Get all members (manifests + collections)
let allMembers = collection.getAllCollections()
```

#### Structural Navigation

```swift
// Get the default tree structure (table of contents)
if let tree = manifest.getDefaultTree() {
    // Traverse the tree
    func printTree(_ node: TreeNode, level: Int = 0) {
        let indent = String(repeating: "  ", count: level)
        print("\(indent)\(node.label)")
        node.nodes.forEach { printTree($0, level: level + 1) }
    }
    printTree(tree)
}

// Get ranges
let ranges = manifest.getAllRanges()
```

#### Multilingual Properties

```swift
// Get property in specific locale
let label = manifest.getLabel(locale: "en")

// Get all language variants
let allLabels = manifest.getLabel() // Returns PropertyValue with all languages

// Work with metadata
let metadata = manifest.getMetadata()
for pair in metadata {
    let label = pair.getLabel()
    let value = pair.getValue()
}
```

#### Thumbnails

```swift
// Get manifest thumbnail
if let thumb = manifest.getThumbnail() {
    let uri = thumb.id
}

// Get canvas thumbnail with size constraints
if let canvas = sequence?.getCanvasByIndex(0),
   let thumb = canvas.getThumbnail() {
    // Use Thumb utility for responsive sizing
    let sizes = Thumb.calculateSizes(
        maxWidth: 400,
        maxHeight: 300,
        width: thumb.getWidth() ?? 1000,
        height: thumb.getHeight() ?? 1000
    )
}
```

### IIIFImage - Image API

#### Loading Image Service Info

```swift
import IIIFImage

// Fetch and parse info.json from a IIIF Image server
let infoURL = URL(string: "https://example.org/iiif/image-id/info.json")!
let data = try await URLSession.shared.data(from: infoURL).0
let info = try JSONDecoder().decode(ImageServiceInfo.self, from: data)

// Get basic information
print("Image size: \(info.width) × \(info.height)")
print("Aspect ratio: \(info.aspectRatio)")
print("Available scale factors: \(info.availableScaleFactors)")
```

#### Generating Tile URLs

```swift
// Generate URL for a specific tile
if let tileURL = info.tileURL(
    column: 0,
    row: 0,
    scaleFactor: 4,
    format: .jpg
) {
    print("Tile URL: \(tileURL)")
    // https://example.org/iiif/image-id/0,0,1024,1024/256,256/0/default.jpg
}
```

#### Working with Tile Grids

```swift
// Get grid information for a specific scale factor
if let grid = info.gridInfo(for: 4) {
    print("Grid at scale 4: \(grid.columns) × \(grid.rows) tiles")
    print("Total tiles: \(grid.tileCount)")
    print("Scaled dimensions: \(grid.totalPixelWidth) × \(grid.totalPixelHeight)")
}

// Get all tiles for a scale factor
let tiles = info.allTiles(for: 4)
for tile in tiles {
    let url = info.tileURL(
        column: tile.column,
        row: tile.row,
        scaleFactor: tile.scaleFactor
    )
    // Load and display tile...
}
```

#### Optimal Scale Factor Selection

```swift
// Choose the best scale factor for your display size
let displaySize = 1920 // pixels
let optimalScale = info.optimalScaleFactor(forDisplaySize: displaySize)
print("Optimal scale factor: \(optimalScale)")

// Use the optimal scale to load tiles
let grid = info.gridInfo(for: optimalScale)
```

#### Pyramid Statistics

```swift
// Print tile pyramid summary
info.printPyramidSummary()
// Output:
// IIIF Image Pyramid Summary
// ==========================
// Full size: 8192 × 8192
// Tile size: 512 × 512
//
// LOD Levels:
//   LOD 0: scaleFactor=32, size=256×256, tiles=1×1 (1 total)
//   LOD 1: scaleFactor=16, size=512×512, tiles=1×1 (1 total)
//   LOD 2: scaleFactor=8, size=1024×1024, tiles=2×2 (4 total)
//   LOD 3: scaleFactor=4, size=2048×2048, tiles=4×4 (16 total)
//   LOD 4: scaleFactor=2, size=4096×4096, tiles=8×8 (64 total)
//   LOD 5: scaleFactor=1, size=8192×8192, tiles=16×16 (256 total)

// Get statistics programmatically
for stats in info.tileStatistics {
    print("Scale \(stats.scaleFactor): \(stats.total) tiles")
}
```

## Architecture

### IIIFManifesto Architecture

The library follows a three-tier inheritance hierarchy matching manifesto.js:

```
JSONLDResource (Base JSON-LD parsing)
  └─ ManifestResource (Common IIIF properties)
       ├─ IIIFResource (Manifest, Collection)
       └─ Canvas, Sequence, Range, Annotation, etc.
```

**Key Components:**
- **PropertyValue**: Handles multilingual IIIF property values with locale matching
- **LabelValuePair**: Represents metadata label-value pairs
- **TreeNode**: Hierarchical structure navigation
- **Utils**: Traversal and search utilities
- **Vocabulary**: IIIF constants and type definitions

### IIIFImage Architecture

The IIIFImage library provides a `Codable` struct-based approach:

**Key Components:**
- **ImageServiceInfo**: Parses IIIF Image API info.json (v2 & v3)
- **Tile/Size/Profile**: Nested types for image service metadata
- **TileCoordinate**: Represents a specific tile in the pyramid
- **TileGridInfo**: Grid calculations for a specific LOD level
- **ImageFormat**: Supported image formats (JPEG, PNG, WebP, etc.)

## Testing

The project uses Swift Testing framework with 116 comprehensive tests covering:

- IIIF Presentation API v2 and v3 compatibility
- Paging logic (LTR/RTL)
- Multilingual properties
- Structural navigation
- Thumbnail resolution
- Metadata extraction
- Canvas and sequence operations

### Running Tests

```bash
swift test                        # Run all tests
swift test --filter SequenceTests # Run specific suite
```

## Project Structure

```
Swift-IIIFManifesto/
├── Package.swift
├── Sources/
│   ├── IIIFManifesto/            # Presentation API library
│   │   ├── IIIFManifesto.swift   # Public API
│   │   ├── JSONLDResource.swift  # Base JSON-LD class
│   │   ├── ManifestResource.swift # Common properties
│   │   ├── IIIFResource.swift    # Manifest/Collection
│   │   ├── Manifest.swift
│   │   ├── Collection.swift
│   │   ├── Canvas.swift
│   │   ├── Sequence.swift
│   │   ├── Range.swift
│   │   ├── Annotation.swift
│   │   ├── PropertyValue.swift   # Multilingual values
│   │   ├── Thumb.swift           # Thumbnail utilities
│   │   ├── Utils.swift           # Traversal utilities
│   │   └── Vocabulary.swift      # IIIF constants
│   └── IIIFImage/                # Image API library
│       └── ImageServiceInfo.swift # Image service parsing & tile generation
└── Tests/
    ├── IIIFManifestoTests/
    │   ├── Fixtures/             # IIIF JSON test data
    │   └── Tests/                # Presentation API test suites
    └── IIIFImageTests/           # Image API test suites
```

## Differences from manifesto.js

### IIIFManifesto

- **No Auth Support**: Authentication flow APIs are not included in this port
- **Swift Conventions**: Uses Swift naming conventions (camelCase for methods)
- **Type Safety**: Leverages Swift's type system and optionals
- **Value Types**: Uses Swift structs where appropriate

### IIIFImage

- **New Addition**: The IIIFImage module is a Swift-specific addition not present in manifesto.js
- **Image API Focus**: Provides utilities specifically for working with IIIF Image API services
- **Tiled Image Support**: Built for high-resolution tiled image viewers with LOD support

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass (`swift test`)
2. New features include test coverage
3. Code follows Swift conventions
4. Updates maintain IIIF Presentation API compliance

## Resources

- [IIIF Presentation API Specification](https://iiif.io/api/presentation/)
- [IIIF Image API Specification](https://iiif.io/api/image/)
- [manifesto.js (original)](https://github.com/IIIF-Commons/manifesto)
- [IIIF Community](https://iiif.io/community/)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

This is a Swift port of [manifesto.js](https://github.com/IIIF-Commons/manifesto), originally developed by the IIIF Community. All credit for the API design and original implementation goes to the manifesto.js contributors.
