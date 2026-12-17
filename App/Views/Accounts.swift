import SwiftUI

struct AccountView: View {
  @EnvironmentObject var store: StudyStore
  @State private var nick = ""
  @State private var email = ""
  @State private var confirm = ""
  @State private var password = ""
  @State private var code = ""
  @State private var signup = false
  @State private var verifying = false
  @State private var busy = false
  @State private var problem = ""

  var body: some View {
    NavigationStack {
      Page {
        Image(systemName: "text.book.closed.fill").font(.largeTitle).foregroundStyle(.indigo)
        Text("MitKarte").font(.largeTitle.bold())
        Text("Sınavına her gün bir adım daha yaklaş.").foregroundStyle(.secondary)
        VStack(alignment: .leading, spacing: 14) {
          if verifying {
            Text("E-postanı kontrol et").font(.title2.bold())
            Text(L("{0} adresine gönderilen altı haneli kodu gir.", email))
            TextField("Doğrulama kodu", text: $code).keyboardType(.numberPad).textContentType(
              .oneTimeCode)
            Button("Geri dön") {
              verifying = false
              code = ""
            }
          } else {
            Picker("Üyelik", selection: $signup) {
              Text("Giriş").tag(false)
              Text("Kayıt").tag(true)
            }.pickerStyle(.segmented)
            TextField("Kullanıcı adı", text: $nick).textContentType(.username)
            TextField("E-posta", text: $email).keyboardType(.emailAddress).textContentType(
              .emailAddress)
            if signup { TextField("E-posta tekrar", text: $confirm).keyboardType(.emailAddress) }
            SecureField("Parola", text: $password).textContentType(
              signup ? .newPassword : .password)
          }
          if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
          if busy { ProgressView() }
          Button(verifying ? L("Doğrula") : signup ? L("Kod gönder") : L("Giriş yap")) {
            busy = true
            Task { await submit() }
          }.primaryAction()
        }.textFieldStyle(.roundedBorder).textInputAutocapitalization(.never)
          .autocorrectionDisabled().panel()
        Button("Çevrimdışı çalış") { store.enter() }
        Text("Misafir çalışmaları bu cihazda saklanır. Arkadaşlarla paylaşım için hesap gerekir.")
          .font(.footnote).foregroundStyle(.secondary)
      }.disabled(busy)
    }
  }
  private func submit() async {
    defer { busy = false }
    problem = ""
    do {
      guard Validation.nickname(nick) else {
        throw Notice("3–24 karakter kullanın (a–z, 0–9 veya _).")
      }
      guard Validation.email(email, confirm: signup ? confirm : email) else {
        throw Notice("Geçerli ve eşleşen bir e-posta adresi girin.")
      }
      guard password.count >= 8 else { throw Notice("En az 8 karakterli bir parola girin.") }
      if signup && !verifying {
        try await Cloud().register(nick, email, password)
        verifying = true
        store.react(.playful, "E-posta kutunu kontrol et.")
      } else {
        let account = try await Cloud().authenticate(
          nick, email, password, code: verifying ? code : nil)
        store.enter(account)
      }
    } catch {
      problem = error.localizedDescription
      store.react(.curious, "Bilgilerini kontrol et.")
    }
  }
}

struct Inbox: View {
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject var store: StudyStore
  @State private var name = ""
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
          ForEach(store.pending) { f in
            Button(L("{0} · Kabul et", f.author.nick)) {
              perform { api in
                _ = try await api.call(
                  "rest/v1/friends?sender=eq." + f.sender.uuidString, "PATCH", ["accepted": true])
              }
            }
          }
        }
        Section("Arkadaşlar") { ForEach(store.contacts) { Text($0.nick) } }
        Section("Paylaşılan kartlar") {
          if store.mail.isEmpty { Text("Henüz kart yok.").foregroundStyle(.secondary) }
          ForEach(store.mail) { message in
            VStack(alignment: .leading, spacing: 8) {
              Text(message.author.nick).font(.caption)
              Text(message.card.word).font(.headline)
              Text(message.card.meaning(language))
              Button("Desteme ekle") {
                store.save(message.card)
                perform { api in
                  _ = try await api.call("rest/v1/inbox?id=eq." + message.id.uuidString, "DELETE")
                }
              }.buttonStyle(.bordered)
            }
          }
        }
      }
    }.studyList().disabled(busy).refreshable { await store.sync() }.task { await store.sync() }
      .navigationTitle(
        "Gelenler")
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
