import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

struct Person: Identifiable, Codable {
  let id: UUID
  let nick: String
}
struct Friendship: Decodable, Identifiable {
  let sender, recipient: UUID
  let accepted: Bool
  let author, target: Person
  var id: String { sender.uuidString + recipient.uuidString }
}
struct Message: Decodable, Identifiable {
  let id: UUID
  let author: Person
  let card: Card
}
struct Session: Decodable {
  let access_token: String
  let refresh_token: String?
  let expires_in: Double?
  struct User: Decodable {
    let id: UUID
    let email_confirmed_at: String?
  }
  let user: User
}
struct Notice: LocalizedError {
  let errorDescription: String?
  init(_ text: String) { errorDescription = L(text) }
}

struct Cloud {
  private enum Compatibility: Error { case oldLookup }
  var token: String?
  var lease: SessionLease?

  static func rotate(_ refresh: String) async throws -> Session {
    let data = try await Cloud().call(
      "auth/v1/token?grant_type=refresh_token", "POST", ["refresh_token": refresh])
    return try confirmedSession(data)
  }
  func call(_ route: String, _ method: String = "GET", _ body: [String: Any]? = nil) async throws
    -> Data
  {
    guard let host = Bundle.main.object(forInfoDictionaryKey: "CloudHost") as? String,
      host.hasSuffix(".supabase.co"),
      let key = Bundle.main.object(forInfoDictionaryKey: "PublicKey") as? String, !key.isEmpty,
      let url = URL(string: "https://\(host)/\(route)")
    else {
      throw Notice("Hesaplar için Supabase ayarları gerekli. Çevrimdışı çalışabilirsiniz.")
    }
    var request = URLRequest(url: url)
    request.httpMethod = method
    if method == "DELETE", route.hasPrefix("rest/v1/friends?") {
      request.setValue("return=representation", forHTTPHeaderField: "Prefer")
    }
    request.setValue(key, forHTTPHeaderField: "apikey")
    let bearer = try await lease?.validToken() ?? token
    if let token = bearer {
      request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
    }
    if let body {
      request.httpBody = try JSONSerialization.data(withJSONObject: body)
      request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    }
    request.cachePolicy = .reloadIgnoringLocalCacheData
    var (data, response) = try await URLSession.shared.data(for: request)
    if (response as? HTTPURLResponse)?.statusCode == 401, let lease {
      let renewed = try await lease.validToken(rejected: bearer)
      request.setValue("Bearer " + renewed, forHTTPHeaderField: "Authorization")
      (data, response) = try await URLSession.shared.data(for: request)
    }
    guard let http = response as? HTTPURLResponse else { throw Notice("Sunucuya ulaşılamadı.") }
    if route == "auth/v1/token?grant_type=refresh_token", [400, 401, 403].contains(http.statusCode)
    {
      throw SessionFailure.expired
    }
    if http.statusCode >= 400,
      let problem = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let code = problem["code"] as? String
    {
      switch code {
      case "PGRST202" where route == "rest/v1/rpc/find_profile": throw Compatibility.oldLookup
      case "PGRST202", "PGRST205": throw Notice("Bu özellik için sunucu güncellemesi gerekiyor.")
      case "MD001": throw Notice("Oyun değişti. Güncel durumu görmek için yenile.")
      case "MD002": throw Notice("İpuçlarından birine uyan bir kelime kur.")
      case "weak_password":
        throw Notice(
          "Sunucu parolayı kabul etmedi. Daha uzun ve farklı karakterler içeren bir parola dene.")
      case "same_password": throw Notice("Önceki parolandan farklı bir parola seç.")
      case "otp_expired": throw Notice("Kod geçersiz veya süresi dolmuş. Yeni bir kod iste.")
      case "invalid_credentials": throw Notice("E-posta veya parola hatalı.")
      case "email_not_confirmed": throw Notice("E-postanızı doğrulayın.")
      case "email_exists", "user_already_exists": throw Notice("Bu kayıt zaten mevcut.")
      case "signup_disabled": throw Notice("Sunucuda yeni hesap kaydı kapalı.")
      default: break
      }
    }
    switch http.statusCode {
    case 200...299: return data
    case 401: throw Notice("Oturum geçersiz. Yeniden giriş yapın.")
    case 409: throw Notice("Bu kayıt zaten mevcut.")
    case 429: throw Notice("Çok fazla deneme. Biraz bekleyin.")
    default:
      throw Notice(L("İşlem tamamlanamadı ({0}). Bilgilerinizi kontrol edin.", http.statusCode))
    }
  }

  func sendRecovery(_ email: String) async throws {
    guard Validation.email(email, confirm: email) else {
      throw Notice("Geçerli ve eşleşen bir e-posta adresi girin.")
    }
    try await EmailLink.request("auth/v1/recover", body: ["email": email], recovery: true)
  }
  func verifyRecovery(_ email: String, code: String) async throws -> Cloud {
    guard Validation.code(code) else { throw Notice("E-postadaki 6–10 haneli kodu girin.") }
    let data = try await call(
      "auth/v1/verify", "POST", ["type": "recovery", "email": email, "token": code])
    return Cloud(token: try Self.confirmedSession(data).access_token)
  }
  func changePassword(_ password: String) async throws {
    guard token?.isEmpty == false else { throw Notice("Oturum geçersiz. Yeniden giriş yapın.") }
    guard password.count >= 8 else { throw Notice("En az 8 karakterli bir parola girin.") }
    _ = try await call("auth/v1/user", "PUT", ["password": password])
    _ = try? await call("auth/v1/logout?scope=local", "POST")
  }

  func register(_ nick: String, _ email: String, _ password: String) async throws {
    try await EmailLink.request(
      "auth/v1/signup", body: ["email": email, "password": password, "data": ["nick": nick]],
      recovery: false)
  }
  static func confirmedSession(_ data: Data) throws -> Session {
    let session = try JSONDecoder().decode(Session.self, from: data)
    guard let confirmed = session.user.email_confirmed_at, !confirmed.isEmpty,
      !session.access_token.isEmpty
    else {
      throw Notice("E-postanızı doğrulayın.")
    }
    return session
  }
  func authenticate(_ email: String, _ password: String, code: String?) async throws
    -> (Session, Person)
  {
    let data: Data
    if let code {
      guard Validation.code(code) else { throw Notice("E-postadaki 6–10 haneli kodu girin.") }
      data = try await call(
        "auth/v1/verify", "POST", ["type": "signup", "email": email, "token": code])
    } else {
      data = try await call(
        "auth/v1/token?grant_type=password", "POST", ["email": email, "password": password])
    }
    return try await Self.account(data)
  }
  static func account(_ data: Data) async throws -> (Session, Person) {
    let session = try confirmedSession(data)
    let api = Cloud(token: session.access_token)
    let rows = try await api.call(
      "rest/v1/profiles?select=id,nick&id=eq." + session.user.id.uuidString)
    guard let person = try JSONDecoder().decode([Person].self, from: rows).first,
      person.id == session.user.id
    else { throw Notice("Kullanıcı bulunamadı.") }
    return (session, person)
  }
  func find(_ name: String) async throws -> Person {
    guard Validation.nickname(name) else { throw Notice("Kullanıcı adını kontrol edin.") }
    let data: Data
    do {
      data = try await call("rest/v1/rpc/find_profile", "POST", ["handle": name])
    } catch Compatibility.oldLookup {
      data = try await call("rest/v1/profiles?nick=eq." + name)
    }
    guard let person = try JSONDecoder().decode([Person].self, from: data).first else {
      throw Notice("Kullanıcı bulunamadı.")
    }
    return person
  }
  func list() async throws -> ([Friendship], [Message]) {
    let friends = try await call(
      "rest/v1/friends?select=*,author:profiles!friends_sender_fkey(*),target:profiles!friends_recipient_fkey(*)"
    )
    let mail = try await call(
      "rest/v1/inbox?select=id,card,author:profiles!inbox_sender_fkey(*)&order=sent.desc")
    return try (
      JSONDecoder().decode([Friendship].self, from: friends),
      JSONDecoder().decode([Message].self, from: mail)
    )
  }
  func send(_ card: Card, to id: UUID) async throws {
    let object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(card))
    _ = try await call("rest/v1/inbox", "POST", ["recipient": id.uuidString, "card": object])
  }
}

extension Cloud {
  static func validatePasswordChange(current: String, new: String, confirmation: String) throws {
    guard !current.isEmpty else { throw Notice("Parola girin.") }
    guard new.count >= 8 else { throw Notice("En az 8 karakterli bir parola girin.") }
    guard new == confirmation else { throw Notice("Yeni parolalar eşleşmiyor.") }
    guard new != current else { throw Notice("Önceki parolandan farklı bir parola seç.") }
  }

  func updatePassword(owner: UUID, current: String, new: String, confirmation: String) async throws {
    try Self.validatePasswordChange(current: current, new: new, confirmation: confirmation)
    guard lease != nil else { throw Notice("Oturum geçersiz. Yeniden giriş yapın.") }
    struct Identity: Decodable { let id: UUID; let email: String }
    let identity = try JSONDecoder().decode(Identity.self, from: try await call("auth/v1/user"))
    guard identity.id == owner else { throw Notice("Oturum geçersiz. Yeniden giriş yapın.") }
    // Require a fresh sign-in even if the server does not mandate current_password.
    let data = try await Cloud().call("auth/v1/token?grant_type=password", "POST",
      ["email": identity.email, "password": current])
    let session = try Self.confirmedSession(data)
    let fresh = Cloud(token: session.access_token)
    do {
      guard session.user.id == owner else { throw Notice("Oturum geçersiz. Yeniden giriş yapın.") }
      try Task.checkCancellation()
      _ = try await fresh.call("auth/v1/user", "PUT", ["password": new, "current_password": current])
    } catch {
      _ = try? await fresh.call("auth/v1/logout?scope=local", "POST")
      throw error
    }
    _ = try? await fresh.call("auth/v1/logout?scope=local", "POST")
  }
}

extension Cloud {
  func wordDuels(owner: UUID, action: DuelAction, game: WordDuel? = nil) async throws -> [WordDuel] {
    var body: [String: Any] = [:]
    if let game {
      body["p_id"] = game.id.uuidString
      body["p_ply"] = game.plays.count
    }
    switch action {
    case .list: body["p_action"] = "list"
    case .invite(let id):
      body["p_action"] = "invite"
      body["p_peer"] = id.uuidString
    case .accept: body["p_action"] = "accept"
    case .cancel: body["p_action"] = "cancel"
    case .resign: body["p_action"] = "resign"
    case .pass: body["p_action"] = "pass"
    case .play(let word):
      guard let game, game.accepted, game.turn == owner, game.choices.contains(word) else {
        throw Notice("İpuçlarından birine uyan bir kelime kur.")
      }
      body["p_action"] = "play"
      body["p_word"] = word
    }
    let data = try await call("rest/v1/rpc/word_duel", "POST", body)
    let games = try JSONDecoder().decode([WordDuel].self, from: data)
    guard games.allSatisfy({ $0.valid(for: owner) }) else {
      throw Notice("Oyun verisi okunamadı. Uygulamayı güncelle.")
    }
    return games
  }
}
