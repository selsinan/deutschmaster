import SwiftUI

struct CloudSettings: View {
  @EnvironmentObject private var store: StudyStore
  @State private var importing = false
  @State private var deciding = false
  var body: some View {
    Section {
      Toggle(
        "Bulut eşitlemesi",
        isOn: Binding(get: { store.cloudEnabled }, set: { store.enableCloud($0) })
      )
      .disabled(store.syncing)
      if store.syncing {
        ProgressView()
      } else {
        if !store.syncNote.isEmpty { Text(L(store.syncNote)).font(.callout) }
        if store.cloudEnabled {
          if store.conflict {
            Button("Çakışmaları çöz") { deciding = true }
              .confirmationDialog(
                "Aynı kayıt iki yerde düzenlenmiş. Tüm çakışmalarda hangi sürüm kalsın?",
                isPresented: $deciding, titleVisibility: .visible
              ) {
                Button("Bu cihaz") { Task { await store.syncProgress(.local) } }
                Button("Bulut") { Task { await store.syncProgress(.remote) } }
                Button("Vazgeç", role: .cancel) {}
              }
          } else {
            Button("Şimdi eşitle", systemImage: "arrow.triangle.2.circlepath") {
              Task { await store.syncProgress() }
            }
          }
        }
        if store.canImport {
          Button("Misafir çalışmalarını aktar") { importing = true }
            .confirmationDialog(
              "Bu cihazdaki tüm misafir çalışmalarını hesabına kopyala? Çakışmalarda hesap sürümü korunur.",
              isPresented: $importing, titleVisibility: .visible
            ) {
              Button("Kopyala") { store.importGuest() }
              Button("Vazgeç", role: .cancel) {}
            }
        }
      }
      Button("Tüm cihazlardan çıkış yap") { Task { await store.logoutEverywhere() } }
    } header: {
      Label(store.person?.nick ?? "", systemImage: "person.icloud")
    } footer: {
      Text(
        "Açınca tüm rotalardaki kartlar, ilerleme, deneme yanıtları, yazı ve diyaloglar Supabase’e kaydedilir. Fotoğraf, PDF ve ses cihazda kalır. Kapatmak bulut kopyasını silmez."
      )
    }
  }
}
