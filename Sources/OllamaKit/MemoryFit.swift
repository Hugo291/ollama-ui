import Foundation

/// Whether a model fits in the memory that this Mac gives to models.
public enum MemoryFit: Sendable, Equatable {
    /// Fits with room for a long context.
    case fits
    /// Fits with a short context only.
    case tight
    /// Part of it would run on the CPU, or it would not load.
    case tooBig

    /// Measured with Ollama on Apple silicon: with a 32K context, models of 3 to 18 GB take 1.04 to 1.07
    /// times their download size, and up to 1.11 times (18 GB) with 256K.
    // ponytail: a ratio of the download size. The exact figure depends on the layers of each model
    // (small ones grow more with the context); reading the GGUF metadata would give it.
    public init(downloadSize: Int64, available: Int64) {
        let size = Double(downloadSize), available = Double(available)
        self = size * 1.2 <= available ? .fits : size * 1.05 <= available ? .tight : .tooBig
    }
}

public extension LibraryTag {
    /// Bytes of a size written by ollama.com: `5.2GB`, or the larger end of `18GB - 19GB`.
    /// Cloud models have none.
    var downloadSize: Int64? {
        guard let match = size?.matches(of: #/(\d+(?:\.\d+)?)\s*([KMGT])B/#).last, let value = Double(match.1) else { return nil }
        let units: [Substring: Double] = ["K": 1e3, "M": 1e6, "G": 1e9, "T": 1e12]
        return Int64(value * units[match.2]!)
    }
}

public extension ModelShowResponse {
    /// The folder where the server keeps its models, read from `FROM /…/models/blobs/sha256-…`.
    var modelsFolder: String? {
        modelfile?.firstMatch(of: #/(?m)^FROM (/.+)/blobs/sha256-/#).map { String($0.1) }
    }
}
