import Foundation
import whisper

/// Serialize inference and release the cached model when the session ends.
public actor GermanDecoder {
  public static let shared = GermanDecoder()
  public enum Failure: Error { case invalidModel, decoding, empty }

  private var cached: OpaquePointer?
  private var source: URL?
  private var idle: Task<Void, Never>?

  public func releaseModel() {
    idle?.cancel()
    idle = nil
    if let cached { whisper_free(cached) }
    cached = nil
    source = nil
  }

  public func transcribe(model: URL, mono16k: [Float], hints: [String]) throws -> String {
    try Task.checkCancellation()
    guard mono16k.count >= 4000, mono16k.count <= 16000 * 370,
      mono16k.contains(where: { abs($0) > 0.001 })
    else { throw Failure.empty }
    var options = whisper_context_default_params()
    #if targetEnvironment(simulator)
      options.use_gpu = false
      options.flash_attn = false
    #endif
    if source != model {
      releaseModel()
      cached = model.path.withCString { whisper_init_from_file_with_params($0, options) }
      if cached != nil { source = model }
    }
    guard let context = cached else { throw Failure.invalidModel }
    idle?.cancel()
    defer {
      idle = Task { [weak self] in
        do { try await Task.sleep(for: .seconds(90)) } catch { return }
        await self?.releaseModel()
      }
    }
    try Task.checkCancellation()
    var params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY)
    params.translate = false
    params.no_context = true
    params.suppress_nst = true
    params.print_realtime = false
    params.print_progress = false
    params.print_timestamps = false
    params.n_threads = Int32(min(6, max(1, ProcessInfo.processInfo.activeProcessorCount - 2)))
    params.abort_callback = { _ in Task.isCancelled }
    let status = "de".withCString { language in
      params.language = language
      // Keep both C strings alive throughout the synchronous decoder call.
      return hints.joined(separator: ", ").withCString { prompt in
        params.initial_prompt = hints.isEmpty ? nil : prompt
        return mono16k.withUnsafeBufferPointer {
          whisper_full(context, params, $0.baseAddress, Int32($0.count))
        }
      }
    }
    try Task.checkCancellation()
    guard status == 0 else { throw Failure.decoding }
    var lines: [String] = []
    for i in 0..<whisper_full_n_segments(context) {
      guard let text = whisper_full_get_segment_text(context, i) else { continue }
      let line = String(cString: text).trimmingCharacters(in: .whitespacesAndNewlines)
      if !line.isEmpty { lines.append(line) }
    }
    // An empty hypothesis counts as missed words in the paired test.
    return lines.joined(separator: " ")
  }
}
