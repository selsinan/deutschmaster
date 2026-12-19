import SwiftUI

struct AccountView: View {
  @EnvironmentObject var store: StudyStore
  @State private var nick = ""
  @State private var email = ""
  @State private var confirm = ""
  @State private var password = ""
  @State private var code = ""
  @State private var reset = false
  @State private var signup = false
  @State private var verifying = false
  @State private var busy = false
  @State private var problem = ""

  var body: some View {
    NavigationStack {
      Page {
        Image("LumiMark").resizable().frame(width: 68, height: 68).clipShape(
          RoundedRectangle(cornerRadius: 19))
        Text("MitKarte").font(.largeTitle.bold())
        Text("Sınavına her gün bir adım daha yaklaş.").foregroundStyle(.secondary)
        VStack(alignment: .leading, spacing: 14) {
          if verifying {
            Text("E-postanı kontrol et").font(.title2.bold())
            Text(verbatim: email)
            Text("E-postada bağlantı varsa bu telefonda aç. Kod geldiyse aşağıya gir.").font(
              .footnote)
            TextField("Doğrulama kodu", text: $code).keyboardType(.numberPad).textContentType(
              .oneTimeCode)
            Button("Bağlantıyı açtım, giriş yap") {
              busy = true
              Task { await submit(usePassword: true) }
            }
            Button("Geri dön") {
              verifying = false
              code = ""
            }
          } else {
            SocialSignIn(busy: $busy, problem: $problem)
            Picker("Üyelik", selection: $signup) {
              Text("Giriş").tag(false)
              Text("Kayıt").tag(true)
            }.pickerStyle(.segmented).onChange(of: signup) { _, _ in problem = "" }
            if signup { TextField("Kullanıcı adı", text: $nick).textContentType(.username) }
            TextField("E-posta", text: $email).keyboardType(.emailAddress).textContentType(
              .emailAddress)
            if signup { TextField("E-posta tekrar", text: $confirm).keyboardType(.emailAddress) }
            PasswordInput(password: $password, new: signup)
            if !signup {
              Button("Parolamı unuttum") { reset = true }

            }
          }
          if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
          if busy || store.linkBusy { ProgressView() }
          Button(verifying ? L("Doğrula") : signup ? L("E-posta gönder") : L("Giriş yap")) {
            busy = true
            Task { await submit() }
          }.primaryAction()
        }.textFieldStyle(.roundedBorder).textInputAutocapitalization(.never)
          .autocorrectionDisabled().panel()
          .studyChange(signup).studyChange(verifying)
        Button("Çevrimdışı çalış") { store.enter() }.buttonStyle(.bordered).controlSize(.large)
        Text("Misafir çalışmaları bu cihazda saklanır. Arkadaşlarla paylaşım için hesap gerekir.")
          .font(.footnote).foregroundStyle(.secondary)
        NavigationLink("Gizlilik politikası") { PrivacyPolicyView() }
      }.disabled(busy || store.linkBusy)
    }
    .onChange(of: store.recoveryLink != nil, initial: true) { _, present in
      if present { reset = true }
    }
    .sheet(isPresented: $reset, onDismiss: { store.recoveryLink = nil }) {
      PasswordReset(email: $email) {
        verifying = false
        signup = false
        code = ""
        password = ""
        problem = ""
        store.react(.happy, "Parola yenilendi. Yeniden giriş yap.")
      }
    }
  }
  private func submit(usePassword: Bool = false) async {
    defer { busy = false }
    problem = ""
    do {
      nick = Validation.accountField(nick)
      email = Validation.accountField(email)
      confirm = Validation.accountField(confirm)
      guard !signup || Validation.nickname(nick) else {
        throw Notice("3–24 karakter kullanın (a–z, 0–9 veya _).")
      }
      guard Validation.email(email, confirm: signup ? confirm : email) else {
        throw Notice("Geçerli ve eşleşen bir e-posta adresi girin.")
      }
      if !signup && password.isEmpty { throw Notice("Parola girin.") }
      if signup && password.count < 8 { throw Notice("En az 8 karakterli bir parola girin.") }
      if signup && !verifying {
        try await Cloud().register(nick, email, password)
        verifying = true
        store.react(.playful, "E-posta kutunu kontrol et.")
      } else {
        let account = try await Cloud().authenticate(
          email, password,
          code: verifying && !usePassword
            ? code.trimmingCharacters(in: .whitespacesAndNewlines) : nil)
        try store.signIn(account)
      }
    } catch {
      problem = error.localizedDescription
      store.react(.curious, "Bilgilerini kontrol et.")
    }
  }
}

private struct PasswordInput: View {
  @Binding var password: String
  let new: Bool
  @State private var visible = false
  var body: some View {
    HStack {
      Group {
        if visible {
          TextField("Parola", text: $password)
        } else {
          SecureField("Parola", text: $password)
        }
      }.textContentType(new ? .newPassword : .password)
      Button {
        visible.toggle()
      } label: {
        Image(systemName: visible ? "eye.slash" : "eye").frame(width: 44, height: 44)
      }.buttonStyle(.borderless).accessibilityLabel(
        Text(visible ? L("Parolayı gizle") : L("Parolayı göster")))
    }
    if new {
      Label(
        "En az 8 karakter", systemImage: password.count >= 8 ? "checkmark.circle.fill" : "circle"
      )
      .font(.footnote).foregroundStyle(.secondary)
    }
  }
}

private struct PasswordReset: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.dismiss) private var dismiss
  @Binding var email: String
  @State private var password = ""
  @State private var code = ""
  @State private var sent = false
  @State private var errorText = ""
  @State private var busy = false
  @State private var recovery: Cloud?
  let onSuccess: () -> Void
  var body: some View {
    NavigationStack {
      Form {
        if store.recoveryLink == nil {
          TextField("E-posta", text: $email).keyboardType(.emailAddress).textContentType(
            .emailAddress
          ).disabled(sent)
        }
        if sent {
          if recovery == nil {
            Text("E-postanı kontrol et")
            Text("E-postada bağlantı varsa bu telefonda aç. Kod geldiyse aşağıya gir.").font(
              .footnote)
            TextField("Doğrulama kodu", text: $code).keyboardType(.numberPad).textContentType(
              .oneTimeCode)
          }
          PasswordInput(password: $password, new: true)
          Button("Geri dön") {
            store.recoveryLink = nil
            sent = false
            recovery = nil
            errorText = ""
            code = ""
            password = ""
          }
        }
        if !errorText.isEmpty { Text(errorText).foregroundStyle(.red) }
        if busy { ProgressView() }
        Button(sent ? L("Parolayı yenile") : L("E-posta gönder")) {
          busy = true
          Task { await submit() }
        }
      }.disabled(busy).interactiveDismissDisabled(busy)
        .onChange(of: store.recoveryLink != nil, initial: true) { _, present in
          if present {
            recovery = store.recoveryLink
            sent = true
            errorText = ""
          }
        }
        .autocorrectionDisabled().textInputAutocapitalization(.never)
        .navigationTitle("Parolamı unuttum")
        .toolbar { Button("İptal") { dismiss() }.disabled(busy) }
    }
  }
  private func submit() async {
    defer { busy = false }
    errorText = ""
    do {
      email = Validation.accountField(email)
      if !sent {
        try await Cloud().sendRecovery(email)
        sent = true
      } else {
        guard password.count >= 8 else { throw Notice("En az 8 karakterli bir parola girin.") }
        if recovery == nil {
          recovery = try await Cloud().verifyRecovery(
            email, code: code.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        guard let recovery else { return }
        try await recovery.changePassword(password)
        AccountVault.remove("email")
        onSuccess()
        dismiss()
      }
    } catch { errorText = error.localizedDescription }
  }
}

struct Inbox: View {
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject var store: StudyStore
  @State private var name = ""
  @State private var editing: Message?
  @State private var deleting: Message?
  @State private var blocking: Person?
  @State private var reporting: Message?
  @State private var blocked: [Person] = []
  @State private var removing: Friendship?
  @State private var renaming: Person?
  @State private var alias = ""
  @State private var busy = false
  var body: some View {
    List {
      if store.person == nil {
        Text("Kart paylaşımı için giriş yapın.")
        Button("Giriş ekranı") { store.logout() }
      } else {
        Section("Arkadaş ekle") {
          TextField("Kullanıcı adı", text: $name).textInputAutocapitalization(.never)
            .autocorrectionDisabled()
          Button("İstek gönder") {
            let query = name
            perform { api in
              let target = try await api.find(query)
              _ = try await api.call("rest/v1/friends", "POST", ["recipient": target.id.uuidString])
              name = ""
            }
          }
        }
        Section("Arkadaşlık istekleri") {
          if store.pending.isEmpty { Text("Bekleyen istek yok.").foregroundStyle(.secondary) }
          ForEach(store.pending) { f in
            HStack {
              Button(L("{0} · Kabul et", f.author.nick)) {
                perform { api in
                  _ = try await api.call(
                    "rest/v1/friends?sender=eq." + f.sender.uuidString, "PATCH", ["accepted": true])
                }
              }
              Spacer()
              Button("Reddet", role: .destructive) { removing = f }
              Button("Engelle", role: .destructive) { blocking = f.author }
            }.buttonStyle(.borderless)
          }
        }
        Section("Arkadaşlar") {
          ForEach(store.friends.filter(\.accepted)) { f in
            let person = f.sender == store.person?.id ? f.target : f.author
            VStack(alignment: .leading, spacing: 8) {
              Text(store.displayName(person)).font(.headline)
              if store.displayName(person) != person.nick { Text("@" + person.nick).font(.caption) }
              HStack {
                Button("Düzenle") {
                  alias = store.displayName(person)
                  renaming = person
                }
                Button("Sil", role: .destructive) { removing = f }
                Button("Engelle", role: .destructive) { blocking = person }
              }.buttonStyle(.bordered)
            }
          }
        }
        if !blocked.isEmpty {
          Section("Engellenenler") {
            ForEach(blocked) { person in
              Button(L("Engeli kaldır · {0}", person.nick)) {
                perform { api in
                  _ = try await api.call(
                    "rest/v1/blocks?target=eq." + person.id.uuidString, "DELETE")
                  blocked.removeAll { $0.id == person.id }
                }
              }
            }
          }
        }
        Section {
          NavigationLink("Kart gönder") { Library() }
        } footer: {
          Text("Kartı aç ve Kart işlemleri menüsünden arkadaşını seç.")
        }
        Section("Gelen kartlar") {
          if store.mail.isEmpty { Text("Henüz kart yok.").foregroundStyle(.secondary) }
          ForEach(store.mail) { message in
            VStack(alignment: .leading, spacing: 8) {
              Text(store.displayName(message.author)).font(.caption)
              Text(message.card.word).font(.headline)
              Text(message.card.meaning(language))
              Menu("Güvenlik") {
                Button("Kartı bildir") { reporting = message }
                Button("Engelle", role: .destructive) { blocking = message.author }
              }.buttonStyle(.borderless)
              let exists = store.book.personal.contains { $0.id == message.card.id }
              if exists {
                Text("Bu kelime kartlarında var. Değişiklik yapmak için Kartlar’dan düzenle.").font(
                  .caption)
              }
              HStack {
                Button("Desteme ekle") { accept(message, card: message.card) }.disabled(
                  exists || !message.card.canSavePersonal)
                Button("Düzenle ve ekle") { editing = message }
                Button("Sil", role: .destructive) { deleting = message }
              }.buttonStyle(.bordered)
            }
          }
        }
      }
    }.studyList().disabled(busy)
      .refreshable { await refreshInbox() }
      .task(id: store.owner) { await refreshInbox() }
      .confirmationDialog(
        "Arkadaşlık ve istek kaldırılır. Yeni istekler ve kartlar engellenir.",
        isPresented: presented($blocking), titleVisibility: .visible, presenting: blocking
      ) { person in
        Button(L("Engelle · {0}", person.nick), role: .destructive) {
          perform { api in
            _ = try await api.call(
              "rest/v1/rpc/block_person", "POST", ["other": person.id.uuidString])
            if !blocked.contains(where: { $0.id == person.id }) { blocked.append(person) }
          }
        }
      }
      .confirmationDialog(
        "Gelen kart ve gönderen bilgisi inceleme için iletilsin mi?",
        isPresented: presented($reporting), titleVisibility: .visible, presenting: reporting
      ) { item in
        Button("Kartı bildir") {
          perform { api in
            _ = try await api.call("rest/v1/rpc/report_card", "POST", ["item": item.id.uuidString])
          }
        }
      }
      .navigationTitle(
        "Arkadaşlar ve kart paylaşımı"
      )
      .sheet(item: $editing) { message in
        CardEditor(draft: message.card) { card in accept(message, card: card) }
      }
      .alert("Bu cihazdaki görünen ad", isPresented: presented($renaming), presenting: renaming) {
        person in
        TextField(person.nick, text: $alias)
        Button("Kaydet") { store.rename(person, to: alias) }
        Button("İptal", role: .cancel) {}
      }
      .confirmationDialog(
        "Gelen kart silinsin mi?", isPresented: presented($deleting), titleVisibility: .visible,
        presenting: deleting
      ) { message in
        Button("Sil", role: .destructive) { discard(message) }
      }
      .confirmationDialog(
        "Arkadaşlık veya istek kaldırılsın mı?", isPresented: presented($removing),
        titleVisibility: .visible, presenting: removing
      ) { link in
        Button("Sil", role: .destructive) {
          perform { api in
            let route =
              "rest/v1/friends?sender=eq." + link.sender.uuidString + "&recipient=eq."
              + link.recipient.uuidString + "&accepted=eq." + String(link.accepted)
            let data = try await api.call(route, "DELETE")
            guard let rows = try JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              rows.count == 1
            else {
              throw Notice("Arkadaşlık kaldırılamadı.")
            }
            store.rename(link.sender == store.person?.id ? link.target : link.author, to: "")
          }
        }
      }
  }
  private func refreshInbox() async {
    struct Block: Decodable { let person: Person }
    guard let id = store.person?.id else {
      blocked = []
      return
    }
    await store.sync()
    guard store.person?.id == id,
      let data = try? await store.api.call(
        "rest/v1/blocks?select=person:profiles!blocks_target_fkey(id,nick)"),
      let rows = try? JSONDecoder().decode([Block].self, from: data), store.person?.id == id
    else { return }
    blocked = rows.map(\.person)
  }
  private func presented<T>(_ value: Binding<T?>) -> Binding<Bool> {
    Binding(get: { value.wrappedValue != nil }, set: { if !$0 { value.wrappedValue = nil } })
  }
  private func accept(_ message: Message, card: Card) {
    guard card.canSavePersonal, !store.book.personal.contains(where: { $0.id == card.id }) else {
      return
    }
    store.save(card)
    discard(message)
  }
  private func discard(_ message: Message) {
    perform { api in
      _ = try await api.call("rest/v1/inbox?id=eq." + message.id.uuidString, "DELETE")
    }
  }
  func perform(_ action: @escaping (Cloud) async throws -> Void) {
    busy = true
    let api = store.api
    Task {
      defer { busy = false }
      do {
        try await action(api)
        store.react(.happy, "Tamamlandı.")
        await store.sync()
      } catch { store.react(.sleepy, error.localizedDescription) }
    }
  }
}

struct ChangePasswordView: View {
  @EnvironmentObject private var store: StudyStore
  @State private var current = ""
  @State private var replacement = ""
  @State private var confirmation = ""
  @State private var busy = false
  @State private var problem = ""

  var body: some View {
    Form {
      Section {
        SecureField("Mevcut parola", text: $current).textContentType(.password)
        SecureField("Yeni parola", text: $replacement).textContentType(.newPassword)
        SecureField("Yeni parolayı tekrarla", text: $confirmation).textContentType(.newPassword)
      } footer: {
        VStack(alignment: .leading, spacing: 6) {
          Text("En az 8 karakter")
          Text("Parolanı değiştirdikten sonra yeniden giriş yapman gerekecek.")
        }
      }
      if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
      Button("Parolamı değiştir") {
        busy = true
        Task { await submit() }
      }.disabled(current.isEmpty || replacement.isEmpty || confirmation.isEmpty)
      if busy { ProgressView() }
    }.disabled(busy).navigationBarBackButtonHidden(busy)
      .navigationTitle("Parolamı değiştir").navigationBarTitleDisplayMode(.inline)
  }

  private func submit() async {
    defer { busy = false }
    guard let owner = store.person?.id else { return }
    let generation = store.generation
    problem = ""
    do {
      try await store.api.updatePassword(owner: owner, current: current, new: replacement, confirmation: confirmation)
      current = ""
      replacement = ""
      confirmation = ""
      guard store.generation == generation, store.person?.id == owner else { return }
      store.logout()
      store.react(.happy, "Parola yenilendi. Yeniden giriş yap.")
    } catch { problem = error.localizedDescription }
  }
}
