import Foundation

#if canImport(Security)
  import Security
#endif

enum SessionFailure: LocalizedError {
  case expired, storage
  var errorDescription: String? {
    switch self {
    case .expired: return L("Oturum geçersiz. Yeniden giriş yapın.")
    case .storage: return L("Anahtar Zinciri açılamadı. Telefonun kilidini açıp tekrar dene.")
    }
  }
}

struct SavedLogin: Codable {
  let person: Person
  let refresh: String
}

/// Secrets are scoped to one Supabase instance and never backed up or synced to iCloud.
enum AccountVault {
  #if canImport(Security)
    private static func query(_ name: String) -> [String: Any] {
      let host = Bundle.main.object(forInfoDictionaryKey: "CloudHost") as? String ?? ""
      return [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "MitKarte") + "." + host,
        kSecAttrAccount as String: name,
      ]
    }
    static func read<T: Decodable>(_ name: String, as type: T.Type) throws -> T? {
      var q = query(name)
      q[kSecReturnData as String] = true
      var item: CFTypeRef?
      let result = SecItemCopyMatching(q as CFDictionary, &item)
      if result == errSecItemNotFound { return nil }
      guard result == errSecSuccess, let data = item as? Data else { throw SessionFailure.storage }
      return try JSONDecoder().decode(type, from: data)
    }
    static func write<T: Encodable>(_ value: T, _ name: String) throws {
      let q = query(name)
      let values: [String: Any] = [
        kSecValueData as String: try JSONEncoder().encode(value),
        kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
      ]
      var status = SecItemUpdate(q as CFDictionary, values as CFDictionary)
      if status == errSecItemNotFound {
        status = SecItemAdd(q.merging(values) { _, b in b } as CFDictionary, nil)
      }
      guard status == errSecSuccess else { throw SessionFailure.storage }
    }
    static func remove(_ name: String) { SecItemDelete(query(name) as CFDictionary) }
  #else
    static func read<T: Decodable>(_ name: String, as type: T.Type) throws -> T? {
      throw SessionFailure.storage
    }
    static func write<T: Encodable>(_ value: T, _ name: String) throws {
      throw SessionFailure.storage
    }
    static func remove(_ name: String) {}
  #endif
}

/// One rotation per login, shared by the inbox, the sync task and interactive calls.
@MainActor final class SessionLease {
  private var saved: SavedLogin
  private var access: String?
  private var expires = Date.distantPast
  private var pending: Task<String, Error>?
  private var closed = false
  var expired: (() -> Void)?
  private let exchange: (String) async throws -> Session
  private let save: (SavedLogin) throws -> Void
  init(
    _ login: SavedLogin, exchange: @escaping (String) async throws -> Session = Cloud.rotate,
    save: @escaping (SavedLogin) throws -> Void = { try AccountVault.write($0, "login") }
  ) {
    saved = login
    self.exchange = exchange
    self.save = save
  }

  func install(_ session: Session) throws {
    guard !closed, session.user.id == saved.person.id,
      session.user.email_confirmed_at?.isEmpty == false,
      let refresh = session.refresh_token, !refresh.isEmpty, !session.access_token.isEmpty
    else { throw SessionFailure.expired }
    saved = SavedLogin(person: saved.person, refresh: refresh)
    try save(saved)
    access = session.access_token
    expires = Date().addingTimeInterval(session.expires_in ?? 3600)
  }

  func validToken(rejected: String? = nil) async throws -> String {
    guard !closed else { throw SessionFailure.expired }
    if let access, access != rejected, expires.timeIntervalSinceNow > 60 { return access }
    if let pending { return try await pending.value }
    let job = Task<String, Error> {
      defer { pending = nil }
      do {
        let session = try await exchange(saved.refresh)
        try install(session)
        return session.access_token
      } catch SessionFailure.expired {
        if !closed { expired?() }
        throw SessionFailure.expired
      }
    }
    pending = job
    return try await job.value
  }
  func close() -> String? {
    closed = true
    pending?.cancel()
    expired = nil
    return access
  }
}
