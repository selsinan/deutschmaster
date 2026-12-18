#if DEBUG
  import SwiftUI

  struct SpeechComparisonView: View {
    @Environment(\.scenePhase) private var phase
    @EnvironmentObject private var store: StudyStore
    @StateObject private var mic = SpeakingRecorder()
    @State private var job: Task<Void, Never>?
    @State private var runs: [SpeechComparison] = []
    @State private var pair: SpeechComparison?
    @State private var busy = false
    @State private var message = ""

    var body: some View {
      Page {
        if !OfflineGermanSpeech.installed {
          Text("Önce bir Sprechen konusu açıp Whisper modelini indir.")
        } else if runs.count < SpeechSample.samples.count {
          let sample = SpeechSample.samples[runs.count]
          VStack(alignment: .leading, spacing: 10) {
            Text("\(runs.count + 1) / \(SpeechSample.samples.count) · \(sample.topic.title)")
              .font(.subheadline.bold()).foregroundStyle(.secondary)
            Text("Cümleyi aynen oku. Aynı kayıt cihazda iki kez işlenir ve silinir.")
              .font(.callout)
            Text(sample.reference).font(.title2.bold()).textSelection(.enabled)
          }.panel()
          if busy {
            ProgressView("Ses işleniyor…")
            Button("İptal") { cancel() }
          } else if let pair {
            result("İpucu kapalı", pair.baseline)
            result("İpucu açık", pair.contextual)
            Button("Sonucu ekle ve ilerle") {
              runs.append(pair)
              self.pair = nil
            }.primaryAction()
            Button("Tekrar kaydet") { self.pair = nil }
          } else if mic.recording {
            Button("Durdur ve karşılaştır") { compare(sample) }.primaryAction()
              .task {
                do {
                  try await Task.sleep(for: .seconds(20))
                  if mic.recording && !busy { compare(sample) }
                } catch {}
              }
            Button("Kaydı sil") { cancel() }
          } else {
            Button("Konuşmaya başla") { begin() }.primaryAction()
          }
          if !message.isEmpty { Text(message).foregroundStyle(.red) }
        }
        if !runs.isEmpty {
          VStack(alignment: .leading, spacing: 10) {
            Text(L("Toplam · {0} kayıt", runs.count)).font(.headline)
            Text(L("İpucu kapalı") + " · " + SpeechMeasurement.summary(runs.map(\.baseline)))
            Text(L("İpucu açık") + " · " + SpeechMeasurement.summary(runs.map(\.contextual)))
          }.panel()
          if runs.count == SpeechSample.samples.count {
            Button("Yeniden çalış") { runs = [] }
          }
        }
        Text(
          "WER kelime hata oranıdır. Düşük değer daha iyidir. Süre, kayıt başına ortalama işlem süresidir. Sonuçlar bu ekrandan çıkınca silinir."
        )
        .font(.footnote).foregroundStyle(.secondary)
      }
      .navigationTitle("Ses tanıma testi").navigationBarTitleDisplayMode(.inline)
      .onDisappear { cancel(); OfflineGermanSpeech.release() }
      .onChange(of: phase) { _, value in if value == .background { cancel() } }
    }

    private func result(_ label: String, _ measurement: SpeechMeasurement) -> some View {
      VStack(alignment: .leading, spacing: 6) {
        Text(L(label)).font(.headline)
        Text(measurement.text.isEmpty ? "—" : measurement.text).textSelection(.enabled)
        Text(SpeechMeasurement.summary([measurement])).font(.footnote.monospacedDigit())
      }.frame(maxWidth: .infinity, alignment: .leading).panel()
    }

    private func begin() {
      guard !busy else { return }
      busy = true
      message = ""
      store.stopSpeech()
      job = Task {
        do {
          try await mic.begin(hints: .none)
          try Task.checkCancellation()
          busy = false
        } catch { failed(error) }
      }
    }

    private func compare(_ sample: SpeechSample) {
      guard !busy, mic.recording else { return }
      busy = true
      job = Task {
        do {
          let result = try await mic.compare(sample, hintsFirst: !runs.count.isMultiple(of: 2))
          try Task.checkCancellation()
          pair = result
          busy = false
        } catch { failed(error) }
      }
    }

    private func failed(_ error: Error) {
      guard !Task.isCancelled else { return }
      message = error is Notice ? error.localizedDescription : L("Kayıt okunamadı. Tekrar dene.")
      cancel()
    }

    private func cancel() {
      job?.cancel()
      mic.cancel()
      busy = false
    }
  }
#endif
