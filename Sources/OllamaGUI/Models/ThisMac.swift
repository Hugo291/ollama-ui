import Foundation
import Metal
import OllamaKit
import SwiftUI

/// What this Mac offers to models. Only meaningful for a server that runs on it.
enum ThisMac {
    /// Memory models can use: the limit Metal sets for the GPU, which is also the one Ollama applies.
    static let modelMemory: Int64 = {
        let physical = Int64(ProcessInfo.processInfo.physicalMemory)
        #if arch(arm64)
        if let device = MTLCreateSystemDefaultDevice() { return Int64(device.recommendedMaxWorkingSetSize) }
        #endif
        return physical * 3 / 4
    }()

    /// Free space on the volume of a folder; `nil` when the folder isn't on this Mac.
    static func freeSpace(at path: String) -> Int64? {
        // The first figure counts the space macOS can purge; some external disks report 0 for it.
        let keys: Set<URLResourceKey> = [.volumeAvailableCapacityForImportantUsageKey, .volumeAvailableCapacityKey]
        guard let values = try? URL(filePath: path).resourceValues(forKeys: keys) else { return nil }
        if let free = values.volumeAvailableCapacityForImportantUsage, free > 0 { return free }
        return values.volumeAvailableCapacity.map(Int64.init)
    }
}

/// "Fits", "Tight" or "Too big", with the figures as tooltip.
struct MemoryFitLabel: View {
    let downloadSize: Int64

    private var fit: MemoryFit { MemoryFit(downloadSize: downloadSize, available: ThisMac.modelMemory) }

    var body: some View {
        let limit = Format.bytes(ThisMac.modelMemory)
        switch fit {
        case .fits:
            Label("Fits", systemImage: "checkmark.circle")
                .foregroundStyle(.green)
                .help(Text("Fits in the \(limit) that this Mac can give to models."))
        case .tight:
            Label("Tight", systemImage: "exclamationmark.circle")
                .foregroundStyle(.orange)
                .help(Text("Close to the \(limit) that this Mac can give to models: use a short context and close other apps."))
        case .tooBig:
            Label("Too big", systemImage: "xmark.circle")
                .foregroundStyle(.red)
                .help(Text("Larger than the \(limit) that this Mac can give to models: it would be very slow, or not load."))
        }
    }
}
