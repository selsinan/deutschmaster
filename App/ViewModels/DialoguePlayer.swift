import AVFoundation
import SwiftUI

/// A single speech queue keeps the turns in order and avoids cutting off the last
/// word when switching voices. Only a completed recording counts as a listen.
@MainActor
final class DialoguePlayer: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
  @Published private(set) var currentTurn: Int?
  @Published private(set) var missingVoice = false
  var playing: Bool { currentTurn != nil }

  private var synthesizer: AVSpeechSynthesizer?
  private var lastTurn = 0
  private var completion: (() -> Void)?

  func play(_ dialogue: ListeningDialogue, only index: Int? = nil, finished: (() -> Void)? = nil) {
    stop()
    let voices = StudyStore.germanVoices
    guard let first = StudyStore.preferredVoice(voices, language: "de-DE") else {
      missingVoice = true
      return
    }
    let alternatives = voices.filter { $0.name != first.name && $0.identifier != first.identifier }
    // Avoid switching to a compact voice just to change gender.
    let peers = alternatives.filter {
      $0.quality == alternatives.first?.quality && (first.quality == .default || $0.quality != .default)
    }
    let second = peers.first { $0.gender != first.gender && $0.gender != .unspecified } ?? peers.first
    let rate = StudyStore.germanRate
    let indices = dialogue.turns.indices.filter { index == nil || index == $0 }
    guard let start = indices.first, let end = indices.last else { return }
    StudyStore.preparePlaybackSession()
    // A delegate callback can arrive after stop. Identify the queue rather than
    // individual utterances, which the speech framework is allowed to copy.
    let engine = AVSpeechSynthesizer()
    engine.delegate = self
    synthesizer = engine
    completion = finished
    currentTurn = start
    lastTurn = end
    for i in indices {
      let spoken = SpeechText.german(dialogue.turns[i])
      let utterance = AVSpeechUtterance(string: spoken)
      let speakerB = !i.isMultiple(of: 2)
      utterance.voice = speakerB ? second ?? first : first
      utterance.rate = rate
      utterance.postUtteranceDelay = i == end ? 0 : SpeechText.pause(after: spoken)
      engine.speak(utterance)
    }
  }

  func stop() {
    let previous = synthesizer
    clear()
    missingVoice = false
    previous?.stopSpeaking(at: .immediate)
  }

  private func clear() {
    synthesizer?.delegate = nil
    synthesizer = nil
    currentTurn = nil
    completion = nil
  }

  nonisolated func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance
  ) {
    let key = ObjectIdentifier(synthesizer)
    Task { @MainActor [weak self] in
      guard let self, let active = self.synthesizer, ObjectIdentifier(active) == key,
        let i = self.currentTurn
      else { return }
      if i < self.lastTurn {
        self.currentTurn = i + 1
      } else {
        let finished = self.completion
        self.clear()
        finished?()
      }
    }
  }

  nonisolated func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance
  ) {
    let key = ObjectIdentifier(synthesizer)
    Task { @MainActor [weak self] in
      guard let self, let active = self.synthesizer, ObjectIdentifier(active) == key else { return }
      self.clear()
    }
  }
}
