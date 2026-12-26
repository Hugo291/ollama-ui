import Foundation
import Testing
@testable import OllamaKit

@Suite("What fits this Mac")
struct MemoryFitTests {
    @Test func fit() {
        // A 16 GB Mac gives about 12 GB to models.
        let available: Int64 = 12_000_000_000
        #expect(MemoryFit(downloadSize: 5_200_000_000, available: available) == .fits)
        #expect(MemoryFit(downloadSize: 11_000_000_000, available: available) == .tight)
        #expect(MemoryFit(downloadSize: 18_000_000_000, available: available) == .tooBig)
    }

    @Test func tagSizes() {
        func bytes(_ size: String?) -> Int64? { LibraryTag(name: "m:t", badges: [], size: size).downloadSize }
        #expect(bytes("5.2GB") == 5_200_000_000)
        #expect(bytes("815MB") == 815_000_000)
        #expect(bytes("18GB - 19GB") == 19_000_000_000)
        #expect(bytes("Medium Usage") == nil)
        #expect(bytes(nil) == nil)
        #expect(LibraryText.size("18GB - 19GB", french: true) == "18\u{00A0}Go - 19\u{00A0}Go")
    }

    @Test func modelsFolder() throws {
        func folder(_ modelfile: String) throws -> String? {
            try JSONDecoder().decode(ModelShowResponse.self, from: JSONEncoder().encode(["modelfile": modelfile])).modelsFolder
        }
        #expect(try folder("# comment\nFROM /Volumes/My Disk/models/blobs/sha256-e8bf\nTEMPLATE x") == "/Volumes/My Disk/models")
        #expect(try folder("FROM qwen3:8b") == nil)
    }
}
