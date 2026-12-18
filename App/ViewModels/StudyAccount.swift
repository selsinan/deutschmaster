import Foundation

extension StudyStore {
  func signIn(_ account: (Session, Person)) throws {
    guard !active else { return }
    let (session, profile) = account
    let lease = SessionLease(SavedLogin(person: profile, refresh: ""))
    try lease.install(session)
    AccountVault.remove("email")
    attach(lease, profile)
  }
  private func attach(_ lease: SessionLease, _ profile: Person) {
    lease.expired = { [weak self, weak lease] in
      guard let self, let lease, self.api.lease === lease else { return }
      self.logout()
      self.react(.curious, "Oturum geçersiz. Yeniden giriş yapın.")
    }
    enter((Cloud(lease: lease), profile))
    scheduleCloud()
  }
  func restoreLogin() {
    guard starting else { return }
    defer { starting = false }
    do {
      guard let saved = try AccountVault.read("login", as: SavedLogin.self) else { return }
      let lease = SessionLease(saved)
      attach(lease, saved.person)
      // Restore cached work offline. The server validates the refresh token before any API use.
      Task { _ = try? await lease.validToken() }
    } catch { react(.sleepy, error.localizedDescription) }
  }
  func receive(_ url: URL) async {
    guard !active, !linkBusy, url.scheme == "mitkarte", url.host == "auth" else { return }
    linkBusy = true
    defer { linkBusy = false }
    do {
      guard let code = EmailLink.code(url),
        let link = try AccountVault.read("email", as: EmailLink.self)
      else { throw SessionFailure.expired }
      let data = try await link.exchange(code)
      guard !active else { return }
      if link.recovery {
        recoveryLink = Cloud(token: try Cloud.confirmedSession(data).access_token)
        AccountVault.remove("email")
      } else {
        try signIn(try await Cloud.account(data))
      }
    } catch {
      react(.curious, "Bağlantı açılamadı. Doğruladıysan giriş yap veya yeni e-posta iste.")
    }
  }

  func logoutEverywhere() async {
    let current = generation
    guard person != nil else { return }
    do {
      _ = try await api.call("auth/v1/logout?scope=global", "POST")
      if current == generation { logout() }
    } catch { if current == generation { react(.curious, error.localizedDescription) } }
  }

  func endExam() {
    readingExam = false
    scheduleCloud()
  }
  func enableCloud(_ on: Bool) {
    guard person != nil, !syncing else { return }
    cloudEnabled = on
    UserDefaults.standard.set(on, forKey: owner + "/cloud")
    syncNote = ""
    conflict = false
    if on { scheduleCloud() } else { scheduled?.cancel() }
  }
  func scheduleCloud() {
    guard cloudEnabled, !conflict, !readingExam, !applying, person != nil else { return }
    if syncing {
      syncingAgain = true
      return
    }
    scheduled?.cancel()
    scheduled = Task { [weak self] in
      do { try await Task.sleep(for: .seconds(2)) } catch { return }
      guard !Task.isCancelled, let self else { return }
      self.scheduled = nil
      await self.syncProgress()
    }
  }

  private func install(_ archive: StudyArchive) throws {
    try archive.install(owner)
    applying = true
    defer { applying = false }
    if let track, let updated = archive.books[track.key], updated != book { book = updated }
  }

  func importGuest() {
    guard person != nil, canImport, !syncing, !readingExam else { return }
    do {
      let guest = try StudyArchive.read("guest")
      flushDraft()
      let local = try StudyArchive.read(owner)
      let combined = try Reconcile(policy: .local).combine(
        base: StudyArchive(), local: local, remote: guest)
      try install(combined)
      UserDefaults.standard.set(true, forKey: owner + "/imported")
      canImport = false
      syncNote = "Misafir çalışmaları kopyalandı."
      scheduleCloud()
    } catch { syncNote = "Veriler okunamadı. Yerel kayıtları kontrol et." }
  }

  func syncProgress(_ policy: Resolution = .ask) async {
    guard cloudEnabled, person != nil, !syncing, !readingExam else { return }
    scheduled?.cancel()
    scheduled = nil
    syncing = true
    let generationAtStart = generation
    defer {
      if generationAtStart == generation {
        syncing = false
        if syncingAgain {
          syncingAgain = false
          scheduleCloud()
        }
      }
    }
    let defaults = UserDefaults.standard
    let ledgerKey = owner + "/syncLedger"
    do {
      let encoder = JSONEncoder()
      var ledger =
        try defaults.data(forKey: ledgerKey).map {
          try JSONDecoder().decode(SyncLedger.self, from: $0)
        } ?? SyncLedger()
      for retry in 0..<3 {
        let row = try await api.snapshot()
        guard generation == generationAtStart, !readingExam else { return }
        let remote = try row?.unpack() ?? StudyArchive()
        flushDraft()
        let current = try StudyArchive.read(owner)
        try current.validate()
        var merged = try ledger.merged(current, remote: remote, policy: retry == 0 ? policy : .ask)
        conflict = false
        if merged.books != current.books || merged.exams != current.exams
          || merged.notes != current.notes
        {
          try install(merged)
        }
        ledger.base = remote
        ledger.pending = nil
        if merged != remote {
          let transaction = UUID()
          merged.receipts[ledger.writer] = transaction
          ledger.pending = merged
          defaults.set(try encoder.encode(ledger), forKey: ledgerKey)
          let accepted = try await api.upload(merged, revision: row?.revision, next: transaction)
          guard generation == generationAtStart else { return }
          if !accepted { continue }
          ledger.base = merged
          ledger.pending = nil
        }
        defaults.set(try encoder.encode(ledger), forKey: ledgerKey)
        syncNote = "Eşitlendi"
        return
      }
      throw SyncIssue.busy
    } catch {
      guard generationAtStart == generation else { return }
      switch error {
      case SyncIssue.conflict:
        conflict = true
        syncNote = "İki cihazda da değişiklik var."
      case SyncIssue.tooLarge: syncNote = "Bulut kaydı 4 MB sınırını aştı."
      case SyncIssue.invalid, is DecodingError:
        syncNote = "Veriler okunamadı. Yerel kayıtları kontrol et."
      default: syncNote = "Eşitleme bekliyor. Bağlantıyı ve Supabase kurulumunu kontrol et."
      }
    }
  }
}
