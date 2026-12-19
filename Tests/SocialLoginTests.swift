import Foundation
import XCTest

@testable import StudyCore

final class SocialLoginTests: XCTestCase {
  func testOffersOnlyEnabledLogins() throws {
    XCTAssertEqual(try SignInOptions.decode(Data(#"{"external":{"apple":true,"email":true}}"#.utf8)),
                   SignInOptions(apple: true))
    XCTAssertEqual(try SignInOptions.decode(Data(#"{"external":{"google":true,"apple":false}}"#.utf8)),
                   SignInOptions(google: true))
    XCTAssertEqual(try SignInOptions.decode(Data(#"{"external":{"email":true}}"#.utf8)), SignInOptions())
    XCTAssertThrowsError(try SignInOptions.decode(Data(#"{"external":{"apple":"true"}}"#.utf8)))
  }

  #if canImport(CryptoKit)
    func testAppleUsesFreshNonceAndRequiresIdentityToken() throws {
      let login = SocialLogin()
      XCTAssertNotEqual(login.appleNonce, SocialLogin().appleNonce)
      XCTAssertEqual(login.appleNonce.count, 64)
      XCTAssertThrowsError(try login.appleExchange(nil))
      XCTAssertThrowsError(try login.appleExchange(Data()))
      let body = try login.appleExchange(Data("opaque".utf8))
      XCTAssertEqual(body, ["provider": "apple", "nonce": login.verifier, "id_token": "opaque"])
      XCTAssertNotEqual(body["nonce"], login.appleNonce)
    }

    func testGoogleUsesIsolatedVerifierAndExactRedirect() throws {
      let login = SocialLogin()
      XCTAssertNotEqual(login.googleChallenge, SocialLogin().googleChallenge)
      let url = try login.googleURL(host: "demo.supabase.co")
      XCTAssertEqual(url.scheme, "https")
      XCTAssertEqual(url.host, "demo.supabase.co")
      XCTAssertEqual(url.path, "/auth/v1/authorize")
      XCTAssertFalse(url.absoluteString.contains(login.verifier))
      let items = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
      let params = Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value ?? "") })
      XCTAssertEqual(params["redirect_to"], "mitkarte://auth/callback")
      XCTAssertEqual(params["provider"], "google")
      XCTAssertEqual(params["code_challenge_method"], "s256")
      XCTAssertEqual(params["code_challenge"], login.googleChallenge)
      XCTAssertEqual(login.googleChallenge.count, 43)
      for host in ["", "other.test", "attacker.test/x.supabase.co", "x@demo.supabase.co"] {
        XCTAssertThrowsError(try login.googleURL(host: host))
      }
      let response = try login.googleExchange(URL(string: EmailLink.redirect + "?code=abc")!)
      XCTAssertEqual(response, ["auth_code": "abc", "code_verifier": login.verifier])
      for invalid in ["mitkarte://other/callback?code=a", "mitkarte://auth/callback?error=denied",
                      "mitkarte://auth/callback?code=a&code=b", "mitkarte://auth/callback#access_token=a"] {
        XCTAssertThrowsError(try login.googleExchange(URL(string: invalid)!))
      }
    }
  #endif
}
