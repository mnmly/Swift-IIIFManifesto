import Foundation

/// Main exports for the IIIFManifesto library
/// Swift port of manifesto.js - IIIF Presentation API utility library

// Public API exports - matching manifesto.js index.ts structure

/// Load a manifest from a URL
public func loadManifest(_ url: String) async throws -> Data {
    return try await Utils.loadManifest(url)
}

/// Parse manifest data into an IIIFResource
public func parseManifest(_ data: Data, options: ManifestoOptions = ManifestoOptions()) throws -> IIIFResource {
    return try Utils.parseManifest(data, options: options)
}
