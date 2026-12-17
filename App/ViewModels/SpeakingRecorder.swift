import AVFoundation
import Speech
import SwiftUI

/// Owns the microphone only for the current turn. No audio goes into the study history.
@MainActor
final class SpeakingRecorder: ObservableObject {
  @Published private(set) var started: Date?
  @Published private(set) var processing = 0
  private var recorder: AVAudioRecorder?
  private var activeID: UUID?
  private var recognition: SFSpeechRecognitionTask?
  private var audioURL: URL?
  private var sessionActive = false
  private var recognizer: SFSpeechRecognizer?
  var recording: Bool { started != nil }
  var interrupted: Bool { recording && recorder?.isRecording != true }

  func begin() async throws {
    let id = UUID()
    activeID = id
    guard await AVAudioApplication.requestRecordPermission() else {
      throw Notice("Ayarlar’da MitKarte için mikrofon izni ver.")
    }
    try Task.checkCancellation()
    let status: SFSpeechRecognizerAuthorizationStatus = await withCheckedContinuation {
      continuation in
      SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
    }
    try Task.checkCancellation()
    guard activeID == id else { throw CancellationError() }
    guard status == .authorized else {
      throw Notice("Ayarlar’da MitKarte için konuşma tanıma izni ver.")
    }
    guard let german = SFSpeechRecognizer(locale: Locale(identifier: "de-DE")),
      german.supportsOnDeviceRecognition, german.isAvailable
    else {
      throw Notice(
        "Cihazda Almanca konuşma tanıma hazır değil. Almanca dikteyi etkinleştir veya yanıtını yaz."
      )
    }
    recognizer = german
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.record, mode: .measurement)
      sessionActive = true
      try session.setActive(true)
      guard session.isInputAvailable else { throw Notice("Mikrofon kullanılamıyor.") }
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

  func finish() async throws -> (answer: SpokenAnswer, partial: Bool) {
    guard let id = activeID, let url = audioURL, let german = recognizer, recording else {
      throw CancellationError()
    }
    releaseMicrophone()
    defer { if id == activeID { cancel() } }
    let file = try AVAudioFile(forReading: url)
    let rate = file.processingFormat.sampleRate
    guard rate > 0, file.length > 0 else { throw Notice("Konuşma algılanmadı. Tekrar dene.") }
    let duration = Double(file.length) / rate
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
        let text = try await recognize(chunk, using: german)
        guard !text.isEmpty else { throw Notice("Konuşma algılanmadı. Tekrar dene.") }
        segments.append(text)
      } catch {
        try Task.checkCancellation()
        guard file.framePosition < file.length || !segments.isEmpty else { throw error }
        incomplete = true
        segments.append("[…]")
      }
    }
    guard let answer = SpokenAnswer(segments.joined(separator: " "), seconds: duration) else {
      throw Notice("Konuşma algılanmadı. Tekrar dene.")
    }
    return (answer, incomplete)
  }

  private func recognize(_ buffer: AVAudioPCMBuffer, using german: SFSpeechRecognizer) async throws
    -> String
  {
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.requiresOnDeviceRecognition = true
    request.shouldReportPartialResults = false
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

  private func releaseMicrophone() {
    recorder?.stop()
    recorder = nil
    started = nil
    if sessionActive {
      sessionActive = false
      let session = AVAudioSession.sharedInstance()
      try? session.setActive(false, options: .notifyOthersOnDeactivation)
      try? session.setCategory(.soloAmbient, mode: .default)
    }
  }
  func cancel() {
    activeID = nil
    releaseMicrophone()
    recognition?.cancel()
    recognition = nil
    recognizer = nil
    processing = 0
    if let url = audioURL { try? FileManager.default.removeItem(at: url) }
    audioURL = nil
  }
}
