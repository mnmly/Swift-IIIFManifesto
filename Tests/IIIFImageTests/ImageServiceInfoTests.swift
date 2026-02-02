import Testing
import Foundation
@testable import IIIFImage

@Suite("ImageServiceInfo")
struct ImageServiceInfoTests {
    
    @Test("Parse User Provided JSON (v3)")
    func testParseV3() throws {
        let json = """
        {
            "@context": "http://iiif.io/api/image/3/context.json",
            "id": "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1",
            "type": "ImageService3",
            "profile": "level2",
            "extraFormats": [
                "png",
                "webp"
            ],
            "preferredFormats": [
                "jpg",
                "png"
            ],
            "protocol": "http://iiif.io/api/image",
            "width": 3208,
            "height": 4260,
            "sizes": [
                {
                    "width": 100,
                    "height": 133
                },
                {
                    "width": 3208,
                    "height": 4260
                }
            ],
            "tiles": [
                {
                    "width": 256,
                    "height": 256,
                    "scaleFactors": [
                        1,
                        2,
                        4,
                        8,
                        16,
                        32
                    ]
                }
            ]
        }
        """.data(using: .utf8)!

        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: json)

        #expect(info.id == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1")
        #expect(info.width == 3208)
        #expect(info.height == 4260)
        #expect(info.extraFormats?.contains("png") == true)
        #expect(info.sizes?.count == 2)
        #expect(info.tiles?.first?.scaleFactors.contains(32) == true)
        #expect(abs(info.aspectRatio - 0.753) < 0.001)
    }
    
    @Test("Tile Utilities")
    func testTileUtilities() throws {
        let json = """
        {
            "id": "http://example.org/image",
            "width": 8192,
            "height": 5464,
            "tiles": [
                {
                    "width": 256,
                    "height": 256,
                    "scaleFactors": [1, 2, 4, 8, 16, 32]
                }
            ]
        }
        """.data(using: .utf8)!
        
        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: json)
        
        #expect(info.availableScaleFactors == [32, 16, 8, 4, 2, 1])
        #expect(info.finestScaleFactor == 1)
        #expect(info.coarsestScaleFactor == 32)
        
        // Grid Info for scale factor 1
        let grid1 = try #require(info.gridInfo(for: 1))
        #expect(grid1.columns == 32) // 8192 / 256
        #expect(grid1.rows == 22)    // ceil(5464 / 256) = 21.34 -> 22
        #expect(grid1.tileCount == 32 * 22)
        
        // Grid Info for scale factor 32
        let grid32 = try #require(info.gridInfo(for: 32))
        #expect(grid32.totalPixelWidth == 256) // 8192 / 32
        #expect(grid32.columns == 1)
        #expect(grid32.rows == 1)
        
        // Optimal Scale Factor
        #expect(info.optimalScaleFactor(forDisplaySize: 100) == 32)  // 8192/32 = 256 >= 100
        #expect(info.optimalScaleFactor(forDisplaySize: 500) == 16)  // 8192/16 = 512 >= 500
        #expect(info.optimalScaleFactor(forDisplaySize: 10000) == 1) // Needs more than full resolution
        
        // Tile URL - Standard Tile (top-left)
        let url1 = try #require(info.tileURL(column: 0, row: 0, scaleFactor: 1))
        #expect(url1.absoluteString == "http://example.org/image/0,0,256,256/256,256/0/default.jpg")
        
        // Tile URL - Edge Tile
        // Column 31: 31 * 256 = 7936. Remaining: 8192 - 7936 = 256. (Still full tile)
        let urlEdge = try #require(info.tileURL(column: 31, row: 21, scaleFactor: 1))
        // Height at row 21: 21 * 256 = 5376. Remaining: 5464 - 5376 = 88.
        #expect(urlEdge.absoluteString == "http://example.org/image/7936,5376,256,88/256,88/0/default.jpg")
        
        // Tile URL - Scale Factor 32
        let url32 = try #require(info.tileURL(column: 0, row: 0, scaleFactor: 32, format: .png))
        #expect(url32.absoluteString == "http://example.org/image/0,0,8192,5464/256,171/0/default.png")
    }
    
    @Test("Parse v2 JSON")
    func testParseV2() throws {
        let json = """
        {
            "@context": "http://iiif.io/api/image/2/context.json",
            "@id": "http://example.org/iiif/image/1",
            "protocol": "http://iiif.io/api/image",
            "width": 6000,
            "height": 4000,
            "sizes": [
                {"width": 150, "height": 100}
            ],
            "profile": [
                "http://iiif.io/api/image/2/level2.json",
                {
                    "formats": ["jpg", "tif"],
                    "qualities": ["color", "gray"]
                }
            ]
        }
        """.data(using: .utf8)!
        
        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: json)
        
        #expect(info.id == "http://example.org/iiif/image/1")
        #expect(info.width == 6000)
        #expect(info.height == 4000)
        
        if case .array(let profileArray) = info.profile {
            #expect(profileArray.count == 2)
            if case .string(let compliance) = profileArray[0] {
                #expect(compliance == "http://iiif.io/api/image/2/level2.json")
            } else {
                Issue.record("Expected first profile element to be a string")
            }
        } else {
            Issue.record("Expected profile to be an array for v2")
        }
    }

    @Test("User Provided Tile URLs")
    func testUserProvidedTileURLs() throws {
        let json = """
        {
            "id": "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/",
            "width": 3208,
            "height": 4260,
            "preferredFormats": ["jpg", "png"],
            "tiles": [
                {
                    "width": 256,
                    "height": 256,
                    "scaleFactors": [1, 2, 4, 8, 16, 32]
                }
            ]
        }
        """.data(using: .utf8)!

        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: json)

        // Verify ID normalization (trailing slash removed)
        #expect(info.id == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1")

        // Scale Factor 8: Image becomes 401x532 (3208/8 x 4260/8)
        // Grid is 2x3 tiles (ceil(401/256)=2, ceil(532/256)=3)

        // Top Left: column 0, row 0
        // Region: 0,0 to 2048,2048 (256*8)
        // Display: 256,256
        let urlTL = try #require(info.tileURL(column: 0, row: 0, scaleFactor: 8))
        #expect(urlTL.absoluteString == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/0,0,2048,2048/256,256/0/default.jpg")

        // Top Right: column 1, row 0
        // Region: 2048,0 -> width: 3208-2048=1160, height: 2048
        // Display: ceil(1160/8)=145, 256
        let urlTR = try #require(info.tileURL(column: 1, row: 0, scaleFactor: 8, format: .jpg))
        #expect(urlTR.absoluteString == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/2048,0,1160,2048/145,256/0/default.jpg")

        // Bottom Left: column 0, row 2
        // Region: 0,4096 -> width: 2048, height: 4260-4096=164
        // Display: 256, ceil(164/8)=21
        let urlBL = try #require(info.tileURL(column: 0, row: 2, scaleFactor: 8, format: .png))
        #expect(urlBL.absoluteString == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/0,4096,2048,164/256,21/0/default.png")

        // Bottom Right: column 1, row 2
        // Region: 2048,4096 -> width: 1160, height: 164
        // Display: 145,21
        let urlBR = try #require(info.tileURL(column: 1, row: 2, scaleFactor: 8, format: .png))
        #expect(urlBR.absoluteString == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/2048,4096,1160,164/145,21/0/default.png")
    }

    @Test("ID Normalization")
    func testIdNormalization() throws {
        let jsonStr = """
        {
            "id": "http://example.org/iiif/",
            "width": 1000,
            "height": 1000,
            "tiles": [{ "width": 256, "scaleFactors": [1] }]
        }
        """
        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: jsonStr.data(using: .utf8)!)
        #expect(info.id == "http://example.org/iiif")
        
        let url = try #require(info.tileURL(column: 0, row: 0, scaleFactor: 1, format: .jpg))
        #expect(url.absoluteString.contains("example.org/iiif/0,0"))
        #expect(!url.absoluteString.contains("example.org/iiif//0,0"))
    }

    @Test("Live Integration")
    func testLiveIntegration() async throws {
        let infoUrl = URL(string: "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1/info.json")!
        let (data, _) = try await URLSession.shared.data(from: infoUrl)
        let info = try JSONDecoder().decode(ImageServiceInfo.self, from: data)

        #expect(info.id == "https://iiif.bodleian.ox.ac.uk/iiif/image/af3a9ef0-09e0-4eaa-b209-bf6160e414f1")
        #expect(info.width == 3208)

        // Test a few critical URLs for 200 OK
        let testTiles = [
            (col: 0, row: 0, sf: 8),      // Top Left
            (col: 1, row: 0, sf: 8),      // Top Right (edge case: partial width)
            (col: 0, row: 2, sf: 8),      // Bottom Left (edge case: partial height)
            (col: 1, row: 2, sf: 8)       // Bottom Right (edge case: both partial)
        ]

        for tile in testTiles {
            let url = try #require(info.tileURL(column: tile.col, row: tile.row, scaleFactor: tile.sf))
            var request = URLRequest(url: url)
            request.httpMethod = "HEAD"

            let (_, response) = try await URLSession.shared.data(for: request)
            let httpResponse = try #require(response as? HTTPURLResponse)

            print("  - Testing URL: \(url.absoluteString) -> Status: \(httpResponse.statusCode)")
            #expect(httpResponse.statusCode == 200, "URL failed with \(httpResponse.statusCode): \(url.absoluteString)")
        }
    }
}
