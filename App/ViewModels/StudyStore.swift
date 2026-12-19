import AVFoundation
import SwiftUI

@MainActor
final class StudyStore: ObservableObject {
  @Published var active = false
  @Published var person: Person?
  @Published var track: Track? { willSet { flushDraft() } }
  private var typing = false
  private var pendingDraft: Task<Void, Never>?
  var savingDraft: Bool { pendingDraft != nil }
  @Published var book = ProgressBook() { didSet { if !typing { persist() } } }

  func editDraft(_ title: String, text: String) {
    pendingDraft?.cancel()
    pendingDraft = Task { [weak self] in
      do { try await Task.sleep(for: .milliseconds(450)) } catch { return }
      self?.flushDraft()
    }
    typing = true
    book.drafts[title] = text
    typing = false
  }

  func flushDraft() {
    guard pendingDraft != nil else { return }
    objectWillChange.send()
    persist()
  }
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
  @Published var starting = true
  @Published var recoveryLink: Cloud?
  @Published var linkBusy = false
  @Published var cloudEnabled = false
  @Published var syncing = false
  @Published var conflict = false
  @Published var syncNote = ""
  @Published var canImport = false
  var scheduled: Task<Void, Never>?
  var syncingAgain = false
  var applying = false
  var readingExam = false
  var generation = UUID()
  private var voice: AVSpeechSynthesizer?
  var owner: String { person?.id.uuidString ?? "guest" }
  private var key: String { owner + "/" + (track?.key ?? "") }
  @Published var morningTurn: DailyChat?
  @Published private(set) var morningPace: Energy?
  func setPace(_ energy: Energy) {
    morningPace = energy
    UserDefaults.standard.set(Date(), forKey: owner + "/morningDate")
    UserDefaults.standard.set(energy.rawValue, forKey: owner + "/morningEnergy")
  }
  private func refreshMorning() {
    let defaults = UserDefaults.standard
    if let date = defaults.object(forKey: owner + "/morningDate") as? Date,
      Calendar.current.isDateInToday(date)
    {
      morningPace = Energy(rawValue: defaults.string(forKey: owner + "/morningEnergy") ?? "")
    } else if let date = book.checkInDay, Calendar.current.isDateInToday(date) {
      setPace(Energy(rawValue: book.energy ?? "") ?? .normal)
    } else {
      morningPace = nil
      morningTurn = nil
    }
  }
  @Published var vocabulary = WordCollection()
  func loadVocabulary(progress: @escaping @Sendable (Int) -> Void = { _ in }) async {
    vocabulary = await Task.detached { WordListFiles.shared.read(progress: progress) }.value
  }
  var cards: [Card] {
    guard let track else { return [] }
    let base = Lexicon.pool(track, personal: book.personal.map(CardLookup.fillingBlanks))
    return base + vocabulary.pool(for: track.level, excluding: base)
  }
  var today: [Card] {
    let available = cards
    return book.drop.compactMap { id in
      guard !book.learned.contains(id) else { return nil }
      return available.first { $0.id == id && track?.level.includes($0.level) == true }
    }
  }
  func displayName(_ friend: Person) -> String {
    UserDefaults.standard.string(forKey: owner + "/alias/" + friend.id.uuidString) ?? friend.nick
  }
  func rename(_ friend: Person, to value: String) {
    let name = String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
    objectWillChange.send()
    UserDefaults.standard.set(
      name.isEmpty || name == friend.nick ? nil : name,
      forKey: owner + "/alias/" + friend.id.uuidString)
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
    flushDraft()
    api = account?.0 ?? Cloud()
    person = account?.1
    UserDefaults.standard.set(true, forKey: "introFinished")
    UserDefaults.standard.set(account == nil, forKey: "resumeGuest")
    active = true
    if person != nil {
      cloudEnabled = UserDefaults.standard.bool(forKey: owner + "/cloud")
      canImport =
        !UserDefaults.standard.bool(forKey: owner + "/imported")
        && (try? StudyArchive.read("guest").empty) == false
    }
    if let data = UserDefaults.standard.data(forKey: owner),
      let saved = try? JSONDecoder().decode(Track.self, from: data)
    {
      choose(saved)
    }
    react(.happy, L("Hoş geldin, {0}!", person?.nick ?? L("misafir")))
  }
  func deleteAccount() async {
    flushDraft()
    guard let id = person?.id else { return }
    do {
      _ = try await api.call("rest/v1/rpc/delete_my_account", "POST", [:])
      let defaults = UserDefaults.standard
      for key in defaults.dictionaryRepresentation().keys
      where key.hasPrefix(id.uuidString + "/") || key == id.uuidString {
        defaults.removeObject(forKey: key)
      }
      if person?.id == id { logout() }
      try LocalCardNotes.shared.remove(id.uuidString)
    } catch { react(.sleepy, error.localizedDescription) }
  }
  func logout() {
    flushDraft()
    generation = UUID()
    scheduled?.cancel()
    cloudEnabled = false
    syncing = false
    syncingAgain = false
    conflict = false
    syncNote = ""
    readingExam = false
    canImport = false
    recoveryLink = nil
    AccountVault.remove("login")
    AccountVault.remove("email")
    if let token = api.lease?.close() {
      Task { _ = try? await Cloud(token: token).call("auth/v1/logout?scope=local", "POST") }
    }
    voice?.stopSpeaking(at: .immediate)
    UserDefaults.standard.set(false, forKey: "resumeGuest")
    morningPace = nil
    morningTurn = nil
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
    guard let track else { return }
    if book.historyStart == nil { book.beginHistory(at: Date()) }
    refreshMorning()
    let pool = cards
    if book.refresh(pool, now: Date(), lessonCount: Lesson.course(track).count, level: track.level)
    {
      react(.playful, L("Bugün için {0} kart hazır.", book.drop.count))
    }
  }
  private func persist() {
    pendingDraft?.cancel()
    pendingDraft = nil
    if track != nil, let data = try? JSONEncoder().encode(book) {
      UserDefaults.standard.set(data, forKey: key)
      if !applying { scheduleCloud() }
    }
  }
  func save(_ source: Card) {
    var card = source
    card.assignedLevel = Level(rawValue: source.level) ?? track?.level
    book.personal.removeAll { $0.id == card.id }
    book.personal.insert(card, at: 0)
    react(.happy, "Kart kaydedildi.")
  }
  func waitForSpeech() async {
    repeat {
      try? await Task.sleep(for: .milliseconds(150))
    } while voice?.isSpeaking == true && !Task.isCancelled
  }
  func stopSpeech() { voice?.stopSpeaking(at: .immediate) }
  static var germanVoices: [AVSpeechSynthesisVoice] {
    AVSpeechSynthesisVoice.speechVoices().filter {
      $0.language == "de-DE" && !$0.voiceTraits.contains(.isNoveltyVoice)
    }
    .sorted { $0.quality.rawValue > $1.quality.rawValue }
  }
  static var germanRate: Float {
    let speed = UserDefaults.standard.double(forKey: "voiceSpeed")
    let factor = (0.85...1.15).contains(speed) ? Float(speed) : 1
    return AVSpeechUtteranceDefaultSpeechRate * factor
  }

  static func preferredVoice(_ choices: [AVSpeechSynthesisVoice], language: String)
    -> AVSpeechSynthesisVoice?
  {
    let preferred = UserDefaults.standard.string(forKey: "germanVoice")
    return choices.first(where: { $0.identifier == preferred })
      ?? choices.first(where: { $0.quality != .default })
      ?? AVSpeechSynthesisVoice(language: language)
  }

  static func preparePlaybackSession() {
    let session = AVAudioSession.sharedInstance()
    if session.category != .playback && session.category != .record {
      try? session.setCategory(.playback, mode: .default)
    }
  }

  func say(_ text: String, slow: Bool = false, language: String = "de-DE") {
    guard !isSilent else {
      react(.sleepy, "Sessiz mod açık.")
      return
    }
    voice?.stopSpeaking(at: .immediate)
    let prose = SpeechText.prose(text)
    guard !prose.isEmpty else { return }
    Self.preparePlaybackSession()
    let speech = AVSpeechUtterance(string: prose)
    let choices =
      language == "de-DE"
      ? Self.germanVoices
      : AVSpeechSynthesisVoice.speechVoices()
        .filter { $0.language == language && !$0.voiceTraits.contains(.isNoveltyVoice) }
        .sorted { $0.quality.rawValue > $1.quality.rawValue }
    speech.voice = Self.preferredVoice(choices, language: language)
    let rate = language == "de-DE" ? Self.germanRate : AVSpeechUtteranceDefaultSpeechRate
    speech.rate = rate * (slow ? 0.82 : 1)
    if voice == nil { voice = AVSpeechSynthesizer() }
    voice?.speak(speech)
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
