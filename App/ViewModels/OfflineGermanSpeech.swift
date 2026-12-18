import AVFoundation
import CryptoKit
import Foundation
import SpeechRuntime

/// The only network request in this recognizer is the user-initiated model download.
/// Neither the decoder nor the downloader sends audio or transcripts.
enum OfflineGermanSpeech {
  static func release() { Task { await GermanDecoder.shared.releaseModel() } }
  private static var model: URL {
    URL.applicationSupportDirectory.appendingPathComponent("Whisper/ggml-base.bin")
  }
  static var installed: Bool { FileManager.default.fileExists(atPath: model.path) }

  static func install() async throws {
    if installed { return }
    guard
      let url = URL(
        string: "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.bin")
    else { throw URLError(.badURL) }
    let request = URLRequest(
      url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 180)
    let session = URLSession(configuration: .ephemeral)
    defer { session.finishTasksAndInvalidate() }
    let (temporary, response) = try await session.download(for: request)
    defer { try? FileManager.default.removeItem(at: temporary) }
    guard let http = response as? HTTPURLResponse, http.statusCode == 200,
      http.url?.scheme == "https"
    else { throw URLError(.badServerResponse) }
    // Fingerprint published in whisper.cpp v1.8.7 models/README.md (multilingual base).
    let file = try FileHandle(forReadingFrom: temporary)
    defer { try? file.close() }
    var digest = Insecure.SHA1()
    while let data = try file.read(upToCount: 1024 * 1024), !data.isEmpty {
      try Task.checkCancellation()
      digest.update(data: data)
    }
    guard
      digest.finalize().map({ String(format: "%02x", $0) }).joined()
        == "465707469ff3a37a2b9b8d8f89f2f99de7299dac"
    else { throw URLError(.cannotDecodeContentData) }
    var directory = model.deletingLastPathComponent()
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    var metadata = URLResourceValues()
    metadata.isExcludedFromBackup = true
    try directory.setResourceValues(metadata)
    try Task.checkCancellation()
    if !installed { try FileManager.default.moveItem(at: temporary, to: model) }
  }

  static func recognize(_ url: URL, hints: SpeechHints) async throws -> String {
    let file = try AVAudioFile(forReading: url)
    guard file.processingFormat.sampleRate == 16000, file.processingFormat.channelCount == 1,
      file.length > 0, file.length <= 16000 * 370,
      let buffer = AVAudioPCMBuffer(
        pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length))
    else { throw GermanDecoder.Failure.empty }
    try file.read(into: buffer)
    guard let channel = buffer.floatChannelData?[0] else { throw GermanDecoder.Failure.empty }
    let samples = Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
    return try await GermanDecoder.shared.transcribe(
      model: model, mono16k: samples, hints: hints.words)
  }
}
