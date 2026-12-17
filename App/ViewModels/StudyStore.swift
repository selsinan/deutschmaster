import AVFoundation
import SwiftUI

@MainActor
final class StudyStore: ObservableObject {
  @Published var active = false
  @Published var person: Person?
  @Published var track: Track?
  @Published var book = ProgressBook() { didSet { persist() } }
  @Published var silentUntil: Date?
  var isSilent: Bool { (silentUntil ?? .distantPast) > Date() }
  func silentMode() {
    stopSpeech()
    silentUntil = isSilent ? nil : Date().addingTimeInterval(900)
  }
  var tone: CompanionTone {
    CompanionTone(rawValue: UserDefaults.standard.string(forKey: "tone") ?? "") ?? .friendly
  }
  @Published var banner: Reaction?
  @Published var friends: [Friendship] = []
  @Published var mail: [Message] = []
  var api = Cloud()
  private let voice = AVSpeechSynthesizer()
  private var owner: String { person?.id.uuidString ?? "guest" }
  private var key: String { owner + "/" + (track?.key ?? "") }
  var cards: [Card] { track.map { Lexicon.pool($0, personal: book.personal) } ?? [] }
  var today: [Card] {
    book.drop.compactMap { id in cards.first { $0.id == id } }
  }
  var contacts: [Person] {
    friends.filter(\.accepted).map { $0.sender == person?.id ? $0.target : $0.author }
  }
  var pending: [Friendship] { friends.filter { $0.recipient == person?.id && !$0.accepted } }

  var explanationVoice: String {
    switch UserDefaults.standard.string(forKey: "translation") {
    case "EN": return "en-US"
    case "DE": return "de-DE"
    default: return "tr-TR"
    }
  }
  func enter(_ account: (Cloud, Person)? = nil) {
    api = account?.0 ?? Cloud()
    person = account?.1
    UserDefaults.standard.set(true, forKey: "introFinished")
    UserDefaults.standard.set(account == nil, forKey: "resumeGuest")
    active = true
    if let data = UserDefaults.standard.data(forKey: owner),
      let saved = try? JSONDecoder().decode(Track.self, from: data)
    {
      choose(saved)
    }
    react(.happy, L("Hoş geldin, {0}!", person?.nick ?? L("misafir")))
  }
  func deleteAccount() async {
    guard let id = person?.id else { return }
    do {
      _ = try await api.call("rest/v1/rpc/delete_my_account", "POST", [:])
      let defaults = UserDefaults.standard
      for key in defaults.dictionaryRepresentation().keys
      where key.hasPrefix(id.uuidString + "/") || key == id.uuidString {
        defaults.removeObject(forKey: key)
      }
      if person?.id == id { logout() }
    } catch { react(.sleepy, error.localizedDescription) }
  }
  func logout() {
    let old = api
    if old.token != nil { Task { _ = try? await old.call("auth/v1/logout", "POST") } }
    voice.stopSpeaking(at: .immediate)
    UserDefaults.standard.set(false, forKey: "resumeGuest")
    active = false
    track = nil
    person = nil
    api = Cloud()
    book = ProgressBook()
    friends = []
    mail = []
    banner = nil
  }
  func choose(_ next: Track) {
    track = next
    UserDefaults.standard.set(try? JSONEncoder().encode(next), forKey: owner)
    book =
      UserDefaults.standard.data(forKey: key).flatMap {
        try? JSONDecoder().decode(ProgressBook.self, from: $0)
      } ?? ProgressBook()
    refresh()
  }
  func refresh() {
    guard track != nil else { return }
    let pool = cards
    if book.refresh(pool, now: Date()) {
      react(.playful, L("Bugün için {0} kart hazır.", book.drop.count))
    }
  }
  private func persist() {
    if track != nil, let data = try? JSONEncoder().encode(book) {
      UserDefaults.standard.set(data, forKey: key)
    }
  }
  func save(_ card: Card) {
    book.personal.removeAll { $0.id == card.id }
    book.personal.insert(card, at: 0)
    react(.happy, "Kart kaydedildi.")
  }
  func waitForSpeech() async {
    repeat {
      try? await Task.sleep(for: .milliseconds(150))
    } while voice.isSpeaking && !Task.isCancelled
  }
  func stopSpeech() { voice.stopSpeaking(at: .immediate) }
  func say(_ text: String, slow: Bool = false, language: String = "de-DE") {
    guard !isSilent else {
      react(.sleepy, "Sessiz mod açık.")
      return
    }
    voice.stopSpeaking(at: .immediate)
    let speech = AVSpeechUtterance(string: text)
    speech.voice = AVSpeechSynthesisVoice(language: language)
    speech.rate = slow ? 0.345 : 0.46
    voice.speak(speech)
  }
  func react(_ mood: Mood, _ text: String) {
    banner = Reaction(mood: mood, text: L(text))
  }
  func feedback(_ correct: Bool) {
    react(correct ? .happy : .curious, correct ? "Richtig! Çok iyi." : tone.retry)
  }
  func sync() async {
    guard let id = person?.id else { return }
    do {
      let result = try await api.list()
      guard person?.id == id else { return }
      (friends, mail) = result
    } catch { if person?.id == id { react(.sleepy, error.localizedDescription) } }
  }
}
