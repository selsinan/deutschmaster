import SwiftUI

struct News: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  var body: some View {
    Page {
      RegionalNews(track: track)
    }.navigationTitle("Nachrichten")
      .onDisappear { store.stopSpeech() }
  }
}

struct AssistantView: View {
  let track: Track
  var context = ""
  @EnvironmentObject private var store: StudyStore
  @State private var question = ""
  @State private var output = ""
  @State private var errorText = ""
  @State private var busy = false
  var body: some View {
    Page {
      Lumi(mood: busy ? .curious : .happy).frame(width: 86, height: 86)
      Text(
        context.isEmpty
          ? L("Almanca bir kelime, cümle veya sınav sorusu sor.")
          : L("Haber hakkında neyi merak ettin?"))
      if let reason = LumiAssistant.unavailable {
        Text(L(reason)).foregroundStyle(.secondary)
        NavigationLink("Çevrimdışı gramer kartları") { GrammarHome() }
      } else {
        TextField("Örneğin, burada neden Dativ kullanıldı?", text: $question, axis: .vertical)
          .lineLimit(2...6).textFieldStyle(.roundedBorder)
        Button("Lumi’ye sor") { ask() }.primaryAction().disabled(
          busy || question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if busy { ProgressView() }
        if !errorText.isEmpty { Text(errorText) }
        if !output.isEmpty {
          StudyText(text: output).panel()
          Button("Dinle") { store.say(output, language: store.explanationVoice) }
          Text("Cihaz içi model hata yapabilir.").font(.caption)
        }
      }
    }.navigationTitle("Lumi").onDisappear { store.stopSpeech() }
  }
  private func ask() {
    busy = true
    errorText = ""
    output = ""
    let lang = UserDefaults.standard.string(forKey: "translation") ?? "TR"
    let style = store.tone.instruction
    Task {
      defer { busy = false }
      do {
        output = try await LumiAssistant.respond(
          "You are a German tutor. Give a brief explanation in \(lang), with a German example for \(track.level.rawValue). \(style) When source material is provided, base news claims only on that material. If unknown, say so.",
          input: "Question: \(question.prefix(450))\nSource: \(context.prefix(3400))")
      } catch { errorText = error.localizedDescription }
    }
  }
}
