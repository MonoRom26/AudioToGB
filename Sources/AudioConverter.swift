import Foundation
import AVFoundation

class AudioConverter: ObservableObject {
    @Published var isConverting = false
    @Published var progressText = "Ready"
    @Published var logs: [String] = []
    @Published var convertedCount = 0
    @Published var totalCount = 0

    func convertFolder(inputURL: URL, outputURL: URL) {
        isConverting = true
        logs.removeAll()
        convertedCount = 0
        totalCount = 0
        progressText = "Scanning folder..."

        DispatchQueue.global(qos: .userInitiated).async {
            let inputAccessed = inputURL.startAccessingSecurityScopedResource()
            let outputAccessed = outputURL.startAccessingSecurityScopedResource()

            defer {
                if inputAccessed { inputURL.stopAccessingSecurityScopedResource() }
                if outputAccessed { outputURL.stopAccessingSecurityScopedResource() }
            }

            let fileManager = FileManager.default
            guard let items = try? fileManager.contentsOfDirectory(
                at: inputURL,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            ) else {
                self.appendLog("❌ Failed to read input folder.")
                self.finish(status: "Error reading folder")
                return
            }

            let mp3Files = items.filter { $0.pathExtension.lowercased() == "mp3" }

            DispatchQueue.main.async {
                self.totalCount = mp3Files.count
            }

            if mp3Files.isEmpty {
                self.appendLog("⚠️ No .mp3 files found in selected folder.")
                self.finish(status: "No MP3 files found")
                return
            }

            self.appendLog("📂 Found \(mp3Files.count) .mp3 file(s).")

            let group = DispatchGroup()

            for (index, fileURL) in mp3Files.enumerated() {
                group.enter()
                let baseName = fileURL.deletingPathExtension().lastPathComponent
                let destURL = outputURL.appendingPathComponent("\(baseName).m4a")

                DispatchQueue.main.async {
                    self.progressText = "Converting \(index + 1)/\(mp3Files.count): \(fileURL.lastPathComponent)"
                }

                // Remove existing destination file if present
                if fileManager.fileExists(atPath: destURL.path) {
                    try? fileManager.removeItem(at: destURL)
                }

                let asset = AVURLAsset(url: fileURL)
                guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetAppleM4A) else {
                    self.appendLog("❌ Unsupported audio format: \(fileURL.lastPathComponent)")
                    group.leave()
                    continue
                }

                exportSession.outputURL = destURL
                exportSession.outputFileType = .m4a

                exportSession.exportAsynchronously {
                    switch exportSession.status {
                    case .completed:
                        DispatchQueue.main.async {
                            self.convertedCount += 1
                        }
                        self.appendLog("✅ Converted: \(baseName).m4a")
                    case .failed:
                        let err = exportSession.error?.localizedDescription ?? "Unknown error"
                        self.appendLog("❌ Failed \(fileURL.lastPathComponent): \(err)")
                    case .cancelled:
                        self.appendLog("⚠️ Cancelled: \(fileURL.lastPathComponent)")
                    default:
                        break
                    }
                    group.leave()
                }

                group.wait()
            }

            self.finish(status: "Done! Converted \(self.convertedCount)/\(mp3Files.count) files.")
        }
    }

    private func appendLog(_ message: String) {
        DispatchQueue.main.async {
            self.logs.append(message)
        }
    }

    private func finish(status: String) {
        DispatchQueue.main.async {
            self.isConverting = false
            self.progressText = status
        }
    }
}
