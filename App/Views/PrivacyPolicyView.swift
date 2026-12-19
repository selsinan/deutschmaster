import SwiftUI

/// Keep the policy readable before login and when studying offline.
struct PrivacyPolicyView: View {
  @AppStorage("translation") private var language = "TR"

  var body: some View {
    List {
      Section { Text(L("privacy.intro")).font(.headline) }
      policySection("local")
      policySection("account")
      policySection("friends")
      policySection("speech")
      policySection("services")
      Section {
        Text(L("privacy.deletionBody"))
        if let mail = Support.mail(language: language) {
          Link(destination: mail) {
            Text(verbatim: "mitkartebittedeutsch@gmail.com")
          }
        }
      } header: {
        Text(L("privacy.deletion"))
      }
      if let url = Bundle.main.url(forResource: "Whisper-Licenses", withExtension: "txt"),
        let licenses = try? String(contentsOf: url, encoding: .utf8) {
        NavigationLink("Açık kaynak lisansları") {
          Page { Text(verbatim: licenses).font(.footnote).textSelection(.enabled) }
            .navigationTitle("Açık kaynak lisansları")
        }
      }
    }.studyList().navigationTitle("Gizlilik politikası").navigationBarTitleDisplayMode(.inline)
  }

  private func policySection(_ key: String) -> some View {
    Section {
      Text(L("privacy." + key + "Body"))
    } header: {
      Text(L("privacy." + key))
    }
  }
}
