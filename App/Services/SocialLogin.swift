import Foundation
#if canImport(CryptoKit)
  import CryptoKit
#endif

/// Supabase only advertises providers that are enabled for this project.
struct SignInOptions: Equatable {
  var apple = false
  var google = false

  static func decode(_ data: Data) throws -> Self {
    struct Settings: Decodable {
      struct External: Decodable {
        let apple: Bool?
        let google: Bool?
      }
      let external: External
    }
    let external = try JSONDecoder().decode(Settings.self, from: data).external
    return Self(apple: external.apple == true, google: external.google == true)
  }
}

#if canImport(CryptoKit)
  /// A fresh, memory-only verifier for one provider sheet. Email recovery uses its own Keychain item.
  struct SocialLogin {
    let verifier = UUID().uuidString + UUID().uuidString
    private var digest: SHA256.Digest { SHA256.hash(data: Data(verifier.utf8)) }
    var appleNonce: String { digest.map { String(format: "%02x", $0) }.joined() }
    var googleChallenge: String {
      Data(digest).base64EncodedString()
        .replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_")
        .replacingOccurrences(of: "=", with: "")
    }

    func googleURL(host: String) throws -> URL {
      guard host.range(of: #"^[a-z0-9-]+\.supabase\.co$"#, options: .regularExpression) != nil
      else { throw Notice("Sunucuya ulaşılamadı.") }
      var parts = URLComponents()
      parts.scheme = "https"
      parts.host = host
      parts.path = "/auth/v1/authorize"
      parts.queryItems = [
        .init(name: "provider", value: "google"),
        .init(name: "redirect_to", value: EmailLink.redirect),
        .init(name: "code_challenge", value: googleChallenge),
        .init(name: "code_challenge_method", value: "s256"),
        .init(name: "prompt", value: "select_account"),
      ]
      guard let url = parts.url else { throw Notice("Sunucuya ulaşılamadı.") }
      return url
    }

    func googleExchange(_ callback: URL) throws -> [String: String] {
      guard let code = EmailLink.code(callback) else {
        throw Notice("Google ile giriş tamamlanamadı. Tekrar dene.")
      }
      return ["auth_code": code, "code_verifier": verifier]
    }

    func appleExchange(_ token: Data?) throws -> [String: String] {
      guard let token, let idToken = String(data: token, encoding: .utf8), !idToken.isEmpty else {
        throw Notice("Apple ile giriş tamamlanamadı. Tekrar dene.")
      }
      return ["provider": "apple", "id_token": idToken, "nonce": verifier]
    }
  }

  extension Cloud {
    static func appleAccount(_ attempt: SocialLogin, token: Data?) async throws -> (Session, Person) {
      let data = try await Cloud().call(
        "auth/v1/token?grant_type=id_token", "POST", attempt.appleExchange(token))
      return try await account(data)
    }

    static func googleAccount(_ attempt: SocialLogin, callback: URL) async throws -> (Session, Person) {
      let data = try await Cloud().call(
        "auth/v1/token?grant_type=pkce", "POST", attempt.googleExchange(callback))
      return try await account(data)
    }
  }
#endif
