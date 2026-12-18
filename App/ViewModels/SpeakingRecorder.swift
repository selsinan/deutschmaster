import AVFoundation
import Speech
import SwiftUI

/// Owns the microphone only for the current turn. No audio goes into the study history.
@MainActor
final class SpeakingRecorder: ObservableObject {
  @Published private(set) var started: Date?
  @Published private(set) var processing = 0
  @Published private(set) var reviewing = false
  private(set) var hints = SpeechHints.none
  private var player: AVAudioPlayer?
  private var recorder: AVAudioRecorder?
  private var activeID: UUID?
  private var recognition: SFSpeechRecognitionTask?
  private var audioURL: URL?
  // AVAudioSession is shared by all practice screens. Enqueue both transitions
  // in order, even when the user cancels while activation is still in flight.
  private static let sessionQueue = DispatchQueue(
    label: "DeutschMaster.speaking.session", qos: .userInitiated)
  private var sessionRequested = false
  private var recognizer: SFSpeechRecognizer?
  var recording: Bool { started != nil }
  var interrupted: Bool { recording && recorder?.isRecording != true }

  private func route(approvedForThisClip: Bool = false) -> SpeechRoute {
    SpeechRoute.choose(
      authorized: SFSpeechRecognizer.authorizationStatus() == .authorized,
      available: recognizer?.isAvailable == true,
      localSupport: recognizer?.supportsOnDeviceRecognition == true,
      approvedForThisClip: approvedForThisClip)
  }
  var canAskApple: Bool { reviewing && route(approvedForThisClip: true) == .apple }
  var automatic: Bool { OfflineGermanSpeech.installed || route() == .local }

  func begin(hints: SpeechHints) async throws {
    try Task.checkCancellation()
    cancel()
    let id = UUID()
    activeID = id
    self.hints = hints
    guard await AVAudioApplication.requestRecordPermission() else {
      throw Notice("Ayarlar’da MitKarte için mikrofon izni ver.")
    }
    try Task.checkCancellation()
    var status = SFSpeechRecognizer.authorizationStatus()
    if !OfflineGermanSpeech.installed && status == .notDetermined {
      status = await withCheckedContinuation { continuation in
        SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
      }
    }
    try Task.checkCancellation()
    guard activeID == id else { throw CancellationError() }
    if status == .authorized {
      recognizer = SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))
    }
    sessionRequested = true
    let ready: Bool = await withCheckedContinuation { continuation in
      Self.sessionQueue.async {
        let session = AVAudioSession.sharedInstance()
        do {
          try session.setCategory(.record, mode: .measurement)
          try session.setActive(true)
          continuation.resume(returning: session.isInputAvailable)
        } catch {
          continuation.resume(returning: false)
        }
      }
    }
    guard activeID == id else { throw CancellationError() }
    if Task.isCancelled {
      cancel()
      throw CancellationError()
    }
    do {
      guard ready else { throw Notice("Mikrofon kullanılamıyor.") }
      let url = FileManager.default.temporaryDirectory.appendingPathComponent("speaking-\(id).caf")
      audioURL = url
      let audio = try AVAudioRecorder(
        url: url,
        settings: [
          AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 16000,
          AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 16,
          AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false,
        ])
      recorder = audio
      guard audio.prepareToRecord(), audio.record() else {
        throw Notice("Mikrofon kullanılamıyor.")
      }
      started = Date()
    } catch {
      cancel()
      throw Notice("Mikrofon kullanılamıyor.")
    }
  }

  #if DEBUG
    /// Same CAF for both runs. No Apple fallback, coaching, storage or transcript corrections.
    func compare(_ sample: SpeechSample, hintsFirst: Bool) async throws -> SpeechComparison {
      guard recording, let url = audioURL, let id = activeID else { throw CancellationError() }
      try await stopRecording()
      defer { if activeID == id { cancel() } }
      func measure(_ terms: SpeechHints) async throws -> SpeechMeasurement {
        try Task.checkCancellation()
        let start = ProcessInfo.processInfo.systemUptime
        let raw = try await OfflineGermanSpeech.recognize(url, hints: terms)
        let elapsed = ProcessInfo.processInfo.systemUptime - start
        try Task.checkCancellation()
        return SpeechMeasurement(
          reference: sample.reference,
          text: GermanTranscript.clean(raw) ?? "", milliseconds: Int((elapsed * 1000).rounded()))
      }
      let first = try await measure(hintsFirst ? sample.hints : .none)
      let second = try await measure(hintsFirst ? .none : sample.hints)
      return SpeechComparison(
        baseline: hintsFirst ? second : first, contextual: hintsFirst ? first : second)
    }
  #endif

  func finish() async throws -> RecordedTurn {
    try await stopRecording()
    return try await transcribe(approvedForThisClip: false)
  }

  func retryLocally() async throws -> RecordedTurn {
    guard reviewing else { throw CancellationError() }
    stopPlayback()
    return try await transcribe(approvedForThisClip: false)
  }

  func transcribeWithApproval() async throws -> RecordedTurn {
    guard reviewing else { throw CancellationError() }
    stopPlayback()
    return try await transcribe(approvedForThisClip: true)
  }

  func play() throws {
    guard reviewing, let url = audioURL else { return }
    stopPlayback()
    StudyStore.preparePlaybackSession()
    let audio = try AVAudioPlayer(contentsOf: url)
    guard audio.play() else { throw Notice("Kayıt okunamadı. Tekrar dene.") }
    player = audio
  }

  func stopPlayback() {
    player?.stop()
    player = nil
  }

  private func transcribe(approvedForThisClip: Bool) async throws -> RecordedTurn {
    try Task.checkCancellation()
    guard let id = activeID, let url = audioURL else { throw CancellationError() }
    defer {
      if activeID == id {
        processing = 0
        recognition = nil
      }
    }
    let file = try AVAudioFile(forReading: url)
    let rate = file.processingFormat.sampleRate
    guard rate > 0, file.length > 0 else { throw Notice("Konuşma algılanmadı. Tekrar dene.") }
    let duration = Double(file.length) / rate
    if !approvedForThisClip && OfflineGermanSpeech.installed {
      let text = try? await OfflineGermanSpeech.recognize(url, hints: hints)
      try Task.checkCancellation()
      guard activeID == id else { throw CancellationError() }
      if let text, let clean = GermanTranscript.clean(text) {
        return capture(duration: duration, text: clean, incomplete: false)
      }
    }
    let choice = route(approvedForThisClip: approvedForThisClip)
    guard choice != .review, let german = recognizer else {
      reviewing = true
      return RecordedTurn(duration: duration, text: "", incomplete: true)
    }
    var segments: [String] = []
    var incomplete = false
    while file.framePosition < file.length {
      try Task.checkCancellation()
      guard id == activeID else { throw CancellationError() }
      let start = file.framePosition
      let count = AVAudioFrameCount(min(file.length - start, AVAudioFramePosition(rate * 48)))
      guard let chunk = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: count)
      else { throw Notice("Kayıt okunamadı. Tekrar dene.") }
      try file.read(into: chunk, frameCount: count)
      guard chunk.frameLength > 0 else { throw Notice("Kayıt okunamadı. Tekrar dene.") }
      // Split long presentations near a pause, below the per-request speech limit.
      if file.framePosition < file.length, file.length - start > AVAudioFramePosition(rate * 4),
        let channel = chunk.floatChannelData?[0]
      {
        let samples = UnsafeBufferPointer(start: channel, count: Int(chunk.frameLength))
        let boundary = SpeechBoundary.split(samples, sampleRate: Int(rate))
        // Ensure even the last request has at least four seconds of audio.
        let end = min(boundary, Int(file.length - start) - 4 * Int(rate))
        chunk.frameLength = AVAudioFrameCount(end)
        file.framePosition = start + AVAudioFramePosition(end)
      }
      processing = segments.count + 1
      do {
        let text = try await recognize(chunk, using: german, route: choice)
        guard !text.isEmpty else { throw Notice("Konuşma algılanmadı. Tekrar dene.") }
        segments.append(text)
      } catch {
        try Task.checkCancellation()
        incomplete = true
        segments.append("[…]")
      }
    }
    try Task.checkCancellation()
    guard activeID == id else { throw CancellationError() }
    let text = segments.joined(separator: " ")
    let usable = SpokenAnswer(text, seconds: duration) != nil
    return capture(duration: duration, text: usable ? text : "", incomplete: incomplete || !usable)
  }

  private func capture(duration: TimeInterval, text: String, incomplete: Bool) -> RecordedTurn {
    let result = RecordedTurn(duration: duration, text: text, incomplete: incomplete, hints: hints)
    reviewing = result.automaticAnswer == nil
    return result
  }

  private func recognize(
    _ buffer: AVAudioPCMBuffer, using german: SFSpeechRecognizer, route: SpeechRoute
  ) async throws
    -> String
  {
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.requiresOnDeviceRecognition = route != .apple
    request.shouldReportPartialResults = false
    request.contextualStrings = hints.words
    request.addsPunctuation = true
    let (stream, continuation) = AsyncThrowingStream<String, Error>.makeStream()
    recognition = german.recognitionTask(with: request) { result, error in
      if let result, result.isFinal {
        continuation.yield(result.bestTranscription.formattedString)
        continuation.finish()
      } else if error != nil {
        continuation.finish(
          throwing: Notice("Almanca konuşma tanınamadı. Tekrar dene veya yanıtını yaz."))
      }
    }
    let current = recognition
    let timeout = Task {
      try await Task.sleep(for: .seconds(60))
      continuation.finish(throwing: Notice("Konuşma tanıma zaman aşımına uğradı."))
    }
    defer {
      timeout.cancel()
      current?.cancel()
      continuation.finish()
    }
    request.append(buffer)
    request.endAudio()
    for try await value in stream {
      try Task.checkCancellation()
      return value
    }
    throw CancellationError()
  }

  private func stopRecording() async throws {
    guard recording, let id = activeID else { throw CancellationError() }
    await withCheckedContinuation { continuation in
      releaseMicrophone { continuation.resume() }
    }
    try Task.checkCancellation()
    guard activeID == id else { throw CancellationError() }
  }

  private func releaseMicrophone(completion: @escaping @Sendable () -> Void = {}) {
    recorder?.stop()
    recorder = nil
    started = nil
    guard sessionRequested else { return completion() }
    sessionRequested = false
    Self.sessionQueue.async {
      let session = AVAudioSession.sharedInstance()
      try? session.setActive(false, options: .notifyOthersOnDeactivation)
      try? session.setCategory(.playback, mode: .default)
      completion()
    }
  }
  func cancel() {
    activeID = nil
    stopPlayback()
    reviewing = false
    releaseMicrophone()
    recognition?.cancel()
    recognition = nil
    recognizer = nil
    processing = 0
    if let url = audioURL { try? FileManager.default.removeItem(at: url) }
    audioURL = nil
  }
}
