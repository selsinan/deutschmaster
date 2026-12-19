import AuthenticationServices
import SwiftUI

struct SocialSignIn: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.webAuthenticationSession) private var browser
  @Environment(\.colorScheme) private var scheme
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.scenePhase) private var phase
  @ScaledMetric(relativeTo: .body) private var buttonHeight: CGFloat = 50
  @Binding var busy: Bool
  @Binding var problem: String
  @State private var options = SignInOptions()
  @State private var appleAttempt: SocialLogin?

  var body: some View {
    VStack(spacing: 12) {
      if options.apple {
        SignInWithAppleButton(.continue) { request in
          problem = ""
          busy = true
          let attempt = SocialLogin()
          appleAttempt = attempt
          request.requestedScopes = [.email]
          request.nonce = attempt.appleNonce
        } onCompletion: { result in
          guard let attempt = appleAttempt else { return }
          appleAttempt = nil
          Task {
            await finish(failure: "Apple ile giriş tamamlanamadı. Tekrar dene.") {
              let credential = try result.get().credential as? ASAuthorizationAppleIDCredential
              return try await Cloud.appleAccount(attempt, token: credential?.identityToken)
            }
          }
        }
        .signInWithAppleButtonStyle(scheme == .dark ? .white : .black)
        .frame(height: max(48, buttonHeight))
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .accessibilityIdentifier("signin.apple")
      }
      if options.google {
        Button {
          problem = ""
          busy = true
          Task {
            await finish(failure: "Google ile giriş tamamlanamadı. Tekrar dene.") {
              let attempt = SocialLogin()
              let host = Bundle.main.object(forInfoDictionaryKey: "CloudHost") as? String ?? ""
              let url = try attempt.googleURL(host: host)
              let callback = try await browser.authenticate(using: url, callbackURLScheme: "mitkarte")
              return try await Cloud.googleAccount(attempt, callback: callback)
            }
          }
        } label: {
          HStack(spacing: 12) {
            Image("GoogleSignIn").renderingMode(.original).frame(width: 22, height: 22)
              .clipped().accessibilityHidden(true)
            Text("Google ile devam et").font(.body.weight(.medium))
              .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
          }
          .foregroundStyle(.black.opacity(0.88)).padding(.horizontal, 16).padding(.vertical, 10)
          .frame(maxWidth: .infinity, minHeight: max(48, buttonHeight))
          .background(.white, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
          .overlay(RoundedRectangle(cornerRadius: 13).strokeBorder(.gray, lineWidth: 1))
        }.buttonStyle(StudyPressStyle()).accessibilityIdentifier("signin.google")
      }
      if options.apple || options.google {
        HStack {
          Rectangle().frame(height: 1)
          Text("veya").font(.footnote).fixedSize()
          Rectangle().frame(height: 1)
        }.foregroundStyle(.secondary)
      }
    }
    .animation(reduceMotion ? nil : .smooth(duration: 0.22), value: options)
    .task { await loadOptions() }
    .onChange(of: phase) { _, state in
      if state == .active && !busy { Task { await loadOptions() } }
    }
  }

  private func loadOptions() async {
    // Do not block email or guest access, or offer a disabled provider.
    guard let data = try? await Cloud().call("auth/v1/settings"),
          let available = try? SignInOptions.decode(data), !Task.isCancelled, !busy else { return }
    options = available
  }

  @MainActor private func finish(
    failure: String, signIn: () async throws -> (Session, Person)
  ) async {
    defer { busy = false }
    do {
      let account = try await signIn()
      guard !store.active, store.recoveryLink == nil, !Task.isCancelled else { return }
      try store.signIn(account)
    } catch let error as ASAuthorizationError where error.code == .canceled {
      return
    } catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
      return
    } catch is CancellationError {
      return
    } catch let error as SessionFailure {
      problem = error.localizedDescription
    } catch {
      problem = L(failure)
    }
  }
}
