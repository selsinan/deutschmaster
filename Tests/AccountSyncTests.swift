import XCTest

@testable import StudyCore

final class AccountSyncTests: XCTestCase {
  func testProviderIndependentEmail() {
    for address in ["test+app@gmail.com", "anna@firma.berlin", "jo@icloud.com", "test@outlook.de"] {
      XCTAssertTrue(Validation.email(address, confirm: address))
    }
  }

  func testCallbackAcceptsOnlySinglePKCECode() {
    XCTAssertEqual(EmailLink.code(URL(string: "mitkarte://auth/callback?code=abc")!), "abc")
    for url in [
      "mitkarte://other/callback?code=a", "https://auth/callback?code=a",
      "mitkarte://auth/callback?code=a&code=b", "mitkarte://auth/callback?code=a#access_token=x",
      "mitkarte://auth/callback?code=",
    ] {
      XCTAssertNil(EmailLink.code(URL(string: url)!))
    }
  }

  @MainActor func testSharedRotationAndSignOut() async throws {
    let person = Person(id: UUID(), nick: "ana")
    var stored = [String]()
    let lease = SessionLease(
      SavedLogin(person: person, refresh: "first"),
      exchange: { token in
        await Task.yield()
        return Session(
          access_token: token + "a", refresh_token: token + "r", expires_in: 3600,
          user: .init(id: person.id, email_confirmed_at: "yes"))
      }, save: { stored.append($0.refresh) })
    let a = Task { try await lease.validToken() }
    let b = Task { try await lease.validToken() }
    let values = try await [a.value, b.value]
    XCTAssertEqual(values, ["firsta", "firsta"])
    XCTAssertEqual(stored, ["firstr"])
    let renewed = try await lease.validToken(rejected: "firsta")
    XCTAssertEqual(renewed, "firstra")
    XCTAssertEqual(lease.close(), renewed)
    do {
      _ = try await lease.validToken()
      XCTFail()
    } catch SessionFailure.expired {}
  }

  @MainActor func testNoAccountSwitchOnRefresh() async throws {
    let login = SavedLogin(person: Person(id: UUID(), nick: "ana"), refresh: "first")
    let lease = SessionLease(login, save: { _ in XCTFail() })
    XCTAssertThrowsError(
      try lease.install(
        Session(
          access_token: "a", refresh_token: "r", expires_in: 3600,
          user: .init(id: UUID(), email_confirmed_at: "yes"))))
  }

  func testMergeAndResolveOnlyOverlaps() throws {
    var base = ProgressBook()
    base.learned = ["old"]
    var l = base
    var r = base
    l.learned = ["new"]
    r.learned.insert("extra")
    l.drafts = ["one": "a"]
    r.drafts = ["two": "b"]
    l.attempts = 2
    r.attempts = 3
    let merged = try Reconcile(policy: .ask).book(base, l, r)
    XCTAssertEqual(merged.learned, ["new", "extra"])
    XCTAssertEqual(merged.attempts, 5)
    XCTAssertEqual(merged.drafts, ["one": "a", "two": "b"])
    r.drafts["one"] = "c"
    XCTAssertThrowsError(try Reconcile(policy: .ask).book(base, l, r))
    XCTAssertEqual(try Reconcile(policy: .local).book(base, l, r).drafts, merged.drafts)
    XCTAssertEqual(try Reconcile(policy: .remote).book(base, l, r).drafts, r.drafts)
  }

  func testLostUploadResponseDoesNotDuplicatePoints() throws {
    var ledger = SyncLedger()
    var progress = ProgressBook()
    progress.attempts = 3
    let key = try XCTUnwrap(StudyArchive.routes.first)
    let local = StudyArchive(books: [key: progress])
    var remote = local
    remote.receipts[ledger.writer] = UUID()
    ledger.pending = remote
    remote.books[key]?.attempts += 2
    let merged = try ledger.merged(local, remote: remote, policy: .ask)
    XCTAssertEqual(merged.books[key]?.attempts, 5)
  }

  func testGuestCopyIsScopedAndValidated() throws {
    let name = UUID().uuidString
    let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
    defer { defaults.removePersistentDomain(forName: name) }
    let sample = StudyArchive(exams: ["exam/abc": MockAttempt()], notes: ["paper/abc": "text"])
    try sample.install("guest", defaults: defaults)
    defaults.set("other", forKey: "other/paper/abc")
    defaults.set("private", forKey: "guest/login")
    let guest = try StudyArchive.read("guest", defaults: defaults)
    XCTAssertEqual(guest, sample)
    try guest.install("user", defaults: defaults)
    XCTAssertEqual(try StudyArchive.read("user", defaults: defaults), sample)
    XCTAssertNil(defaults.string(forKey: "user/login"))
    XCTAssertThrowsError(
      try StudyArchive(notes: ["login": "invalid"]).install("user", defaults: defaults))
  }
}
