import SwiftUI

struct ListeningStudio: View {
  let track: Track
  let sets: [ListeningDialogue]
  let scroll: ScrollViewProxy
  @EnvironmentObject private var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @StateObject private var player = DialoguePlayer()
  @State private var round: ListeningRound
  @State private var showText = false
  @State private var changesMode = false
  private enum Anchor { case top, questions }

  init(track: Track, sets: [ListeningDialogue], initial: ListeningDialogue, scroll: ScrollViewProxy)
  {
    self.track = track
    self.sets = sets
    self.scroll = scroll
    _round = State(
      initialValue: ListeningRound(initial, format: ListeningFormat(track: track), examPace: false))
  }

  private var dialogue: ListeningDialogue { round.dialogue }
  private var textVisible: Bool { round.canRead && (showText || store.isSilent) }
  private var itemNumber: Int { (sets.firstIndex { $0.id == dialogue.id } ?? 0) + 1 }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      selection.id(Anchor.top)
      recording
      if round.canRead {
        if store.isSilent {
          transcript
        } else {
          DisclosureGroup("Konuşma metni", isExpanded: $showText) {
            transcript.padding(.top, 10)
          }.panel()
        }
      }
      VStack(alignment: .leading, spacing: 8) {
        if let score = round.score {
          Label(
            L("{0} doğru / {1} soru", score, dialogue.questions.count),
            systemImage: score == dialogue.questions.count
              ? "checkmark.seal.fill" : "list.bullet.clipboard"
          )
          .font(.title3.bold())
        } else {
          Text(verbatim: round.format.instruction).font(.headline)
          Text(L("{0} / {1} yanıtlandı", round.answers.count, dialogue.questions.count))
            .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
        }
        ProgressView(
          value: Double(round.score ?? round.answers.count), total: Double(dialogue.questions.count)
        )
        .tint(round.submitted ? .teal : .indigo)
      }.id(Anchor.questions)
      ForEach(dialogue.questions.indices, id: \.self) { i in
        ListeningQuestionCard(
          number: i + 1, question: dialogue.questions[i],
          selected: round.answers[i], checked: round.submitted,
          evidence: dialogue.evidence(for: dialogue.questions[i]),
          isSilent: store.isSilent, playing: player.playing,
          select: { round.choose($0, for: i) },
          replay: { player.play(dialogue, only: dialogue.questions[i].evidence - 1) })
      }
      actions
    }
    .toolbar {
      ToolbarItem(placement: .topBarTrailing) {
        if player.playing {
          Button {
            player.stop()
          } label: {
            Label("Durdur", systemImage: "stop.fill")
          }
        }
      }
    }
    .onDisappear { player.stop() }
    .onChange(of: store.silentUntil) { _, _ in player.stop() }
    .onChange(of: phase) { _, state in if state == .background { player.stop() } }
    .confirmationDialog(
      "Modu değiştirince tur yeniden başlayacak.", isPresented: $changesMode,
      titleVisibility: .visible
    ) {
      Button("Yeni tur başlat") { restart(dialogue, exam: !round.examPace) }
      Button("İptal", role: .cancel) {}
    }
  }

  private var selection: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(verbatim: "\(track.name)  ·  \(itemNumber) / \(sets.count)")
        .font(.subheadline.weight(.medium)).foregroundStyle(.secondary)
      Menu {
        ForEach(sets) { item in
          Button {
            if item.id != dialogue.id { restart(item, exam: round.examPace) }
          } label: {
            if item.id == dialogue.id {
              Label(item.title, systemImage: "checkmark")
            } else {
              Text(item.title)
            }
          }
        }
      } label: {
        Label(dialogue.title, systemImage: "chevron.down.circle").font(.title2.bold())
          .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
      }.tint(.indigo)
    }
  }

  private var recording: some View {
    VStack(alignment: .leading, spacing: 14) {
      Toggle(
        "Sınav temposu",
        isOn: Binding(
          get: { round.examPace },
          set: { newMode in
            if player.playing || !round.answers.isEmpty || round.plays > 0 {
              changesMode = true
            } else {
              restart(dialogue, exam: newMode)
            }
          })
      ).tint(.indigo)
      if round.submitted {
        Label("Metni açıp her konuşmacıyı ayrı dinleyebilirsin.", systemImage: "text.bubble")
          .font(.footnote).foregroundStyle(.secondary)
      } else if round.examPace {
        Text(
          L(
            "Dinleme hakkı · {0} / {1} kullanıldı. Metin kontrolden sonra açılır.", round.plays,
            round.format.repetitions)
        )
        .font(.footnote).foregroundStyle(.secondary)
      } else {
        Text("Özgün alıştırma · İstediğin kadar dinle.").font(.footnote).foregroundStyle(.secondary)
      }
      HStack(spacing: 10) {
        speaker(0)
        Image(systemName: "waveform").font(.title2).foregroundStyle(.indigo)
        speaker(1)
      }
      if let turn = player.currentTurn {
        ProgressView(value: Double(turn + 1), total: Double(dialogue.turns.count))
          .tint(.indigo).accessibilityLabel("Konuşma sırası")
      }
      if !store.isSilent {
        Button {
          if player.playing {
            player.stop()
          } else {
            store.stopSpeech()
            player.play(dialogue) { round.finishedPlayback() }
          }
        } label: {
          Label(
            player.playing
              ? L("Durdur") : round.plays == 0 ? L("Diyaloğu dinle") : L("Tekrar dinle"),
            systemImage: player.playing ? "stop.fill" : "play.fill"
          )
          .frame(maxWidth: .infinity)
        }.primaryAction().tint(.indigo).disabled(!round.canPlay)
      }
      QuietButton().font(.subheadline)
      if player.missingVoice {
        Text("Almanca ses bulunamadı. iPhone ayarlarından Almanca ses indir veya metinle çalış.")
          .font(.footnote)
      }
    }.panel()
  }

  private func speaker(_ number: Int) -> some View {
    let active = player.currentTurn.map { $0 % 2 == number } ?? false
    return HStack(spacing: 5) {
      Image(systemName: active ? "waveform.circle.fill" : "person.circle")
      Text(verbatim: number == 0 ? "A" : "B")
    }.font(.headline).frame(maxWidth: .infinity).padding(.vertical, 10)
      .foregroundStyle(active ? Color.white : Color.primary)
      .background(active ? Color.indigo : Color.indigo.opacity(0.10), in: Capsule())
      .accessibilityElement(children: .combine)
      .accessibilityAddTraits(active ? .isSelected : [])
  }

  private var transcript: some View {
    VStack(alignment: .leading, spacing: 12) {
      ForEach(dialogue.turns.indices, id: \.self) { i in
        let first = i.isMultiple(of: 2)
        HStack(alignment: .top, spacing: 10) {
          Text(verbatim: first ? "A" : "B").font(.subheadline.bold()).padding(8)
            .background((first ? Color.indigo : Color.teal).opacity(0.15), in: Circle())
          StudyText(text: dialogue.turns[i])
          if !store.isSilent {
            Button {
              player.play(dialogue, only: i)
            } label: {
              Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
            }.disabled(player.playing).accessibilityLabel("Bu satırı dinle")
          }
        }.padding(8)
          .background(
            player.currentTurn == i ? Color.indigo.opacity(0.10) : .clear,
            in: RoundedRectangle(cornerRadius: 14))
      }
    }
  }

  @ViewBuilder private var actions: some View {
    if round.submitted {
      Button {
        restart(sets[itemNumber % sets.count], exam: round.examPace)
      } label: {
        Label("Sonraki diyalog", systemImage: "arrow.right")
      }.primaryAction()
      Button("Yeniden dene") { restart(dialogue, exam: round.examPace) }
      Button("Konuşma metni") {
        showText = true
        go(.top)
      }
    } else {
      if round.plays == 0 && !textVisible {
        Text(
          round.examPace
            ? L("Kontrolden önce diyaloğu sonuna kadar dinle.")
            : L("Kontrol için diyaloğu dinle veya metni aç.")
        )
        .font(.footnote).foregroundStyle(.secondary)
      }
      Button("Cevapları kontrol et") {
        guard round.submit(usingText: textVisible) else { return }
        player.stop()
        if round.score == dialogue.questions.count {
          store.book.tasks.insert(Skill.listen.rawValue)
        }
        go(.questions)
      }.primaryAction().disabled(!round.canSubmit(usingText: textVisible))
    }
  }

  private func restart(_ item: ListeningDialogue, exam: Bool) {
    player.stop()
    showText = false
    round = ListeningRound(item, format: round.format, examPace: exam)
    go(.top)
  }
  private func go(_ target: Anchor) {
    withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
      scroll.scrollTo(target, anchor: .top)
    }
  }
}

private struct ListeningQuestionCard: View {
  let number: Int
  let question: ListeningQuestion
  let selected: Int?
  let checked: Bool
  let evidence: String
  let isSilent: Bool
  let playing: Bool
  let select: (Int) -> Void
  let replay: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack(alignment: .top, spacing: 10) {
        Text(verbatim: "\(number)").font(.subheadline.bold()).monospacedDigit()
          .frame(minWidth: 28, minHeight: 28).background(.indigo.opacity(0.12), in: Circle())
        Text(question.prompt).font(.headline).fixedSize(horizontal: false, vertical: true)
      }
      if question.kind == .match && !checked {
        Menu {
          ForEach(question.options.indices, id: \.self) { i in
            Button(question.optionLabel(i)) { select(i) }
          }
        } label: {
          Label(
            selected.map(question.optionLabel) ?? L("Eşleştir"),
            systemImage: "chevron.up.chevron.down"
          )
          .multilineTextAlignment(.leading).frame(
            maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }.buttonStyle(.bordered)
      } else {
        ForEach(question.options.indices, id: \.self) { i in
          if question.kind != .match || i == selected || i == question.answer {
            option(i)
          }
        }
      }
      if checked {
        Divider()
        Label(
          selected == question.answer
            ? L("Doğru") : L("Doğru yanıt · ") + question.optionLabel(question.answer),
          systemImage: selected == question.answer
            ? "checkmark.circle.fill" : "arrow.uturn.backward"
        )
        .font(.subheadline.bold())
        StudyText(text: evidence)
        if !isSilent {
          Button(action: replay) {
            Label("İlgili cümleyi dinle", systemImage: "speaker.wave.2")
          }.font(.subheadline).disabled(playing)
        }
      }
    }.panel()
  }

  private func option(_ i: Int) -> some View {
    let chosen = i == selected
    let correct = checked && i == question.answer
    let wrong = checked && chosen && !correct
    let color: Color = correct ? .green : wrong ? .red : .indigo
    let icon =
      correct
      ? "checkmark.circle.fill"
      : wrong ? "xmark.circle.fill" : chosen ? "largecircle.fill.circle" : "circle"
    return Button {
      select(i)
    } label: {
      HStack(alignment: .top, spacing: 9) {
        Image(systemName: icon).foregroundStyle(color)
        Text(verbatim: question.optionLabel(i)).fixedSize(horizontal: false, vertical: true)
        Spacer(minLength: 0)
      }
      .multilineTextAlignment(.leading).padding(11).frame(minHeight: 44)
      .background(
        color.opacity(chosen || correct ? 0.14 : 0.045), in: RoundedRectangle(cornerRadius: 13)
      )
      .contentShape(Rectangle())
    }.buttonStyle(.plain).disabled(checked)
      .accessibilityAddTraits(chosen ? .isSelected : [])
  }
}
