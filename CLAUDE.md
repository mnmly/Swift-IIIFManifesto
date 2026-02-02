# Swift IIIFManifesto

Swift port of [manifesto.js](../manifesto) - IIIF Presentation API utility library for client and server.

## Project Overview

This is a Swift implementation of the IIIF (International Image Interoperability Framework) Presentation API library, ported from the TypeScript/JavaScript manifesto.js library.

### Status: ALL PRIORITIES COMPLETE! ✅

**105/105 tests passing** - Full Swift port of manifesto.js (Non-Auth) complete!

**Test Progress:**
- ✅ **Priority 1 (Core API)** - All tests passing (100%)
- ✅ **Priority 2 (Presentation API 3)** - All tests passing (100%)
- ✅ **Priority 3 (Features)** - All tests passing (100%)
- ✅ **Priority 4 (Manifests)** - All tests passing (100%)

**Status:** Production ready! All features from manifesto.js (excluding Auth) have been implemented and verified.

## Accessible Folders

- `../manifesto` - Source TypeScript/JavaScript codebase at `/Users/mnmly/Development-local/Studio/021_Factum_Ipogeo/manifesto`

## Project Structure

```
Swift-IIIFManifesto/
├── Package.swift                          # Swift package manifest (Swift 6.0+)
├── Sources/IIIFManifesto/                 # Library source code
│   ├── IIIFManifesto.swift               # Public API exports
│   ├── IIIFResource.swift                # Manifest/Collection specific
│   ├── JSONLDResource.swift              # Base JSON-LD class
│   ├── ManifestResource.swift            # Common IIIF property accessors
│   ├── Manifest.swift                    # IIIF Manifest
│   ├── Collection.swift                  # IIIF Collection
│   ├── Canvas.swift                      # Canvas resource
│   ├── Sequence.swift                    # Sequence (paging & logic)
│   ├── Annotation.swift                  # Annotation
│   ├── AnnotationBody.swift              # Annotation Body
│   ├── AnnotationPage.swift              # Annotation Page
│   ├── AnnotationList.swift              # Legacy Annotation List
│   ├── Range.swift                       # Range (structure)
│   ├── Service.swift                     # IIIF Services
│   ├── PropertyValue.swift               # Multilingual property values
│   ├── LabelValuePair.swift              # Metadata label-value pairs
│   ├── LanguageMap.swift                 # Language map
│   ├── Thumb.swift                       # UI Thumbnail utility [NEW]
│   ├── Thumbnail.swift                   # IIIF Thumbnail resource
│   ├── Duration.swift                    # Temporal duration
│   ├── TreeNode.swift                    # Structural tree nodes
│   ├── Rendering.swift                   # Rendering resource
│   ├── Utils.swift                       # Utility & Traversal logic
│   └── Vocabulary.swift                  # IIIF Constants & Enums
└── Tests/IIIFManifestoTests/
    ├── Fixtures/                         # IIIF JSON fixtures
    ├── Tests/                            # Unit test suites
        ├── SequenceTests.swift           # Paging & Label search tests
        ├── MetadataTests.swift           # Logo & Homepage tests
        ├── UtilsTraversalTests.swift     # Deep tree traversal tests
        └── ...
```

## Testing Approach

### Framework: Swift Testing (macOS 15+, Swift 6+)

Uses modern Swift Testing with `@Suite` and `@Test` attributes.

### Running Tests

```bash
swift test                    # Run all tests
swift test --filter SequenceTests # Run specific suite
```

## Implementation Status

### ✅ Complete - Core Infrastructure
- **3-Tier Architecture**: `JSONLDResource` -> `ManifestResource` -> `IIIFResource` matching manifesto.js logic.
- **PropertyValue**: Complete IIIF v2 & v3 property value parsing with locale matching.
- **LabelValuePair**: Metadata label-value pair parsing.
- **Traversal logic**: Recursive `traverseAndFind` and `getResourceById` for deep manifest searches.

### ✅ Complete - Models & Navigation
- **Manifest/Collection**: Member iteration, viewing directions, and behaviors.
- **Sequence Paging**: LTR/RTL paging calculations, next/prev page index logic.
- **Canvas Features**: Canonical image URI generation, aspect ratios, duration support.
- **Structural Ranges**: Full tree/TOC generation with `getDefaultTree()`.
- **Thumb Utility**: Specialized class for responsive thumbnails.

### ✅ Complete - Metadata & Branding
- **Logo Resolution**: Enhanced search traversing manifest and provider agents.
- **Extended Links**: Support for `related`, `seeAlso`, `homepage`, and `license`.

## Recent Updates

### 2026-02-01: Enhanced Paging, Metadata, and Utility Gaps
**Major sync to achieve full feature parity with manifesto.js (excluding Auth)**

**Changes:**
1. **Sequence Paging**: Implemented `getPagedIndices`, `getNextPageIndex`, and `getPrevPageIndex` with RTL support.
2. **Fuzzy Label Search**: Added `getCanvasIndexByLabel` supporting numeric normalization and page ranges (e.g., "100-101").
3. **Enhanced Branding**: Robust `getLogo()` resolution via `provider` agents.
4. **Recursive Utilities**: Added `Utils.traverseAndFind` for deep manifest object lookup.
5. **Thumb Utility**: Created `Thumb.swift` for UI-side thumbnail dimension calculations.
6. **Metadata Links**: Added `getHomepage()`, `getRelated()`, `getSeeAlso()`, and `getLicense()`.

### 2026-02-01: Complete 3-Tier Architecture Matching manifesto.js
**Refactor to align Swift architecture with TypeScript manifesto.js inheritance hierarchy**

```
JSONLDResource
  └─ ManifestResource
       ├─ IIIFResource (Manifest, Collection)
       └─ (Annotation, Canvas, Range, Sequence, etc.)
```
