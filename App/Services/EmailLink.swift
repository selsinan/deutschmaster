import Foundation

#if canImport(CryptoKit)
  import CryptoKit
#endif

struct EmailLink: Codable {
  static let redirect = "mitkarte://auth/callback"
  let verifier: String
  let recovery: Bool
  let created: Date
  static func code(_ url: URL) -> String? {
    guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false),
      parts.scheme == "mitkarte", parts.host == "auth", parts.path == "/callback",
      parts.user == nil, parts.password == nil, parts.port == nil,
      parts.fragment == nil, let items = parts.queryItems, items.count == 1,
      items.first?.name == "code", let code = items.first?.value,
      !code.isEmpty, code.count <= 512
    else { return nil }
    return code
  }
  static func request(_ route: String, body: [String: Any], recovery: Bool) async throws {
    #if canImport(CryptoKit) && canImport(Security)
      let verifier = UUID().uuidString + UUID().uuidString
      let digest = SHA256.hash(data: Data(verifier.utf8))
      let challenge = Data(digest).base64EncodedString().replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
      let link = EmailLink(verifier: verifier, recovery: recovery, created: Date())
      let params = body.merging(["code_challenge": challenge, "code_challenge_method": "s256"]) {
        _, new in new
      }
      _ = try await Cloud().call(
        route + "?redirect_to=mitkarte%3A%2F%2Fauth%2Fcallback", "POST", params)
      try AccountVault.write(link, "email")
    #else
      throw SessionFailure.storage
    #endif
  }
  func exchange(_ code: String) async throws -> Data {
    guard Date().timeIntervalSince(created) < 86400 else { throw SessionFailure.expired }
    return try await Cloud().call(
      "auth/v1/token?grant_type=pkce", "POST", ["auth_code": code, "code_verifier": verifier])
  }
}
