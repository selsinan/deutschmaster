import SwiftUI

@MainActor
final class DuelSession: ObservableObject {
  @Published private(set) var games: [WordDuel] = []
  @Published private(set) var busy = false
  @Published private(set) var problem = ""
  @Published private(set) var loaded = false
  private var refreshID: UUID?

  func visible(in store: StudyStore) -> [WordDuel] {
    guard let me = store.person?.id else { return [] }
    let contacts = Set(store.contacts.map(\.id))
    return games.filter { ($0.host == me || $0.guest == me) && contacts.contains($0.opponent(of: me)) }
  }

  func pending(in store: StudyStore) -> Int {
    guard let me = store.person?.id else { return 0 }
    return visible(in: store).filter { $0.needsAction(me) }.count
  }

  func run(_ store: StudyStore, _ action: DuelAction = .list, game: WordDuel? = nil) async {
    guard !busy, !Task.isCancelled, let me = store.person?.id else { return }
    let generation = store.generation
    let token: UUID?
    if case .list = action {
      guard refreshID == nil else { return }
      token = UUID()
      refreshID = token
    } else {
      // Give a confirmed move priority over a read already in flight.
      token = nil
      refreshID = nil
      busy = true
    }
    defer {
      if token == nil { busy = false }
      else if refreshID == token { refreshID = nil }
    }
    do {
      let result = try await store.api.wordDuels(owner: me, action: action, game: game)
      guard refreshID == token, me == store.person?.id, generation == store.generation else {
        return
      }
      games = result
      loaded = true
      problem = ""
    } catch {
      guard !Task.isCancelled, refreshID == token, me == store.person?.id,
        generation == store.generation else { return }
      problem = error.localizedDescription
    }
  }
}

struct DuelLobby: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @EnvironmentObject private var session: DuelSession
  @State private var selected: UUID?
  @State private var invite: Person?

  var body: some View {
    Group {
      if let me = store.person?.id {
        matches(me)
      } else {
        ContentUnavailableView {
          Label("Kelime düellosu", systemImage: "person.2.fill")
        } description: {
          Text("İki telefondan sırayla oynamak için arkadaşınla giriş yapın. Diğer oyunları çevrimdışı oynayabilirsin.")
        } actions: {
          Button("Giriş ve kayıt") { store.logout() }.primaryAction()
        }
      }
    }.navigationTitle("Kelime düellosu").navigationBarTitleDisplayMode(.inline)
  }

  private func matches(_ me: UUID) -> some View {
    let matches = session.visible(in: store)
    let current = matches.filter { !$0.finished }
    let available = store.contacts.filter { person in
      !current.contains { $0.opponent(of: me) == person.id }
    }
    return List {
      Section {
        Label("3 tur · Her harf 1 puan", systemImage: "textformat.abc").font(.headline)
        Text("Aynı harflerle sırayla iki farklı kelime kurun. En çok puanı toplayan kazanır.")
          .font(.subheadline)
      }
      if !session.problem.isEmpty {
        Text(session.problem).foregroundStyle(.secondary)
      } else if !session.loaded {
        ProgressView("Yükleniyor…")
      }
      gameRows("Sıra sende", current.filter { $0.needsAction(me) }, me)
      gameRows("Bekleyen oyunlar", current.filter { !$0.needsAction(me) }, me)
      if session.loaded {
        Section("Arkadaş davet et") {
          ForEach(available) { person in
            Button { invite = person } label: {
              Label(store.displayName(person), systemImage: "person.badge.plus")
            }.disabled(session.busy)
          }
          NavigationLink {
            Inbox()
          } label: {
            Label("Arkadaş ekle", systemImage: "person.2")
          }
        }
        gameRows("Son sonuçlar", matches.filter(\.finished), me)
      }
    }.studyList()
      .toolbar {
        ToolbarItem(placement: .primaryAction) {
          if session.busy { ProgressView() }
          else {
            Button { Task { await refresh() } } label: {
              Label("Yenile", systemImage: "arrow.clockwise")
            }
          }
        }
      }
      .refreshable { await refresh() }
      .task(id: phase) {
        guard phase == .active else { return }
        await refresh()
        while !Task.isCancelled && session.loaded && session.problem.isEmpty {
          do { try await Task.sleep(for: .seconds(20)) } catch { return }
          await session.run(store)
        }
      }
      .confirmationDialog("Oyun daveti", isPresented: Binding(
        get: { invite != nil }, set: { if !$0 { invite = nil } }
      ), presenting: invite) { friend in
        Button(L("Davet gönder · {0}", store.displayName(friend))) {
          Task { await session.run(store, .invite(friend.id)) }
        }
        Button("Vazgeç", role: .cancel) {}
      }
      .navigationDestination(item: $selected) { id in
        DuelMatch(session: session, id: id, me: me)
      }
  }

  private func refresh() async {
    await store.sync()
    guard !Task.isCancelled else { return }
    await session.run(store)
  }

  @ViewBuilder private func gameRows(_ title: LocalizedStringKey, _ games: [WordDuel], _ me: UUID)
    -> some View
  {
    if !games.isEmpty {
      Section(title) {
        ForEach(games) { game in
          Button { selected = game.id } label: {
            HStack {
              let peer = game.opponent(of: me)
              let contact = store.contacts.first { $0.id == peer }
              Text(contact.map(store.displayName) ?? L("Arkadaş")).font(.headline)
              Spacer()
              if game.accepted {
                Text(verbatim: "\(game.score(me)) – \(game.score(peer))").monospacedDigit()
              } else {
                Text(game.host == me ? L("Davet gönderildi") : L("Oyun daveti"))
              }
              Image(systemName: "chevron.right").font(.caption).accessibilityHidden(true)
            }.frame(minHeight: 44).contentShape(Rectangle())
          }
        }
      }
    }
  }
}

private struct DuelMatch: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @AppStorage("translation") private var language = "TR"
  @ObservedObject var session: DuelSession
  let id: UUID
  let me: UUID
  @State private var ending: WordDuel?
  private var game: WordDuel? { session.games.first { $0.id == id } }

  var body: some View {
    Page {
      if let game {
        let peer = game.opponent(of: me)
        let friend = store.contacts.first { $0.id == peer }.map(store.displayName) ?? L("Arkadaş")
        let mine = game.score(me), theirs = game.score(peer)
        VStack(spacing: 10) {
          Text(L("Tur {0} / 3", game.round)).font(.subheadline).monospacedDigit()
          HStack {
            Text("Sen").frame(maxWidth: .infinity)
            Text(verbatim: "\(mine) – \(theirs)").font(.title.bold()).monospacedDigit()
              .fixedSize().foregroundStyle(.indigo)
            Text(verbatim: friend).frame(maxWidth: .infinity)
          }
          if game.finished {
            Text(mine == theirs ? L("Berabere") : mine > theirs ? L("Kazandın!") : L("{0} kazandı", friend))
              .font(.headline)
          } else if game.accepted {
            Text(game.turn == me ? L("Sıra sende") : L("Sıradaki oyuncu · {0}", friend))
          } else if game.host == me {
            Text("Davet gönderildi")
          } else {
            Button("Daveti kabul et") { submit(.accept, game) }.primaryAction().disabled(session.busy)
          }
        }.panel()
        if !session.problem.isEmpty { Text(session.problem).foregroundStyle(.secondary) }
        if game.accepted && !game.finished && game.turn == me, let board = game.board {
          DuelTiles(board: board, choices: game.choices, busy: session.busy) { submit($0, game) }
            .id(game.plays.count)
        }
        ForEach(game.plays.indices.reversed(), id: \.self) { i in
          let word = game.plays[i]
          VStack(alignment: .leading, spacing: 6) {
            let name = (i.isMultiple(of: 2) ? game.host : game.guest) == me ? L("Sen") : friend
            Text(L("{0} · {1} puan", name, word.count)).font(.subheadline).foregroundStyle(.secondary)
            if let card = WordDuel.card(word) {
              Text(verbatim: card.word + " · " + card.meaning(language)).font(.headline)
              Text(verbatim: card.example)
            } else {
              Text("Pas")
            }
          }.panel()
        }
        if !game.finished {
          Button(role: .destructive) { ending = game } label: {
            Text(game.accepted ? L("Oyundan ayrıl") : game.host == me ? L("Daveti geri çek") : L("Reddet"))
          }.frame(minHeight: 44).disabled(session.busy)
        }
      } else {
        Text("Bu oyun artık açık değil.")
      }
    }.navigationTitle("Kelime düellosu").navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .primaryAction) {
          if session.busy { ProgressView() }
          else {
            Button { Task { await session.run(store) } } label: {
              Label("Yenile", systemImage: "arrow.clockwise")
            }
          }
        }
      }
      .confirmationDialog("Oyun iki oyuncu için de kapanacak.", isPresented: Binding(
        get: { ending != nil }, set: { if !$0 { ending = nil } }
      ), titleVisibility: .visible, presenting: ending) { match in
        Button("Kapat", role: .destructive) { submit(match.accepted ? .resign : .cancel, match) }
        Button("Vazgeç", role: .cancel) {}
      }
      .task(id: phase) {
        guard phase == .active else { return }
        while !Task.isCancelled, let match = game, !match.finished {
          if !match.needsAction(me) { await session.run(store) }
          do { try await Task.sleep(for: .seconds(12)) } catch { return }
        }
      }
  }

  private func submit(_ action: DuelAction, _ match: WordDuel) {
    Task { await session.run(store, action, game: match) }
  }
}

private struct DuelTiles: View {
  let board: DuelBoard
  let choices: [String]
  let busy: Bool
  let submit: (DuelAction) -> Void
  @State private var picked: [Int] = []
  @State private var confirmPass = false
  @AppStorage("translation") private var language = "TR"
  @Environment(\.dynamicTypeSize) private var typeSize
  private var word: String { board.word(using: picked) ?? "" }

  var body: some View {
    VStack(spacing: 14) {
      Text("İpuçlarından birine uyan bir kelime kur.").font(.headline)
      Text(choices.compactMap { WordDuel.card($0)?.meaning(language) }.joined(separator: "  ·  "))
        .foregroundStyle(.secondary).multilineTextAlignment(.center)
      HStack {
        Text(verbatim: word.isEmpty ? "…" : word.uppercased()).font(.title2.bold())
        Spacer()
        Button { _ = picked.popLast() } label: {
          Label("Geri al", systemImage: "delete.left").labelStyle(.iconOnly)
            .frame(width: 44, height: 44)
        }.disabled(picked.isEmpty)
      }
      let letters = Array(board.letters)
      LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6),
                               count: typeSize.isAccessibilitySize ? 3 : 5), spacing: 6) {
        ForEach(letters.indices, id: \.self) { i in
          let used = picked.contains(i)
          Button { picked.append(i) } label: {
            Text(verbatim: letters[i].uppercased()).font(.title2.bold())
              .frame(maxWidth: .infinity, minHeight: 48)
              .background(.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
              .contentShape(Rectangle())
          }.disabled(used)
        }
      }
      if !word.isEmpty && !choices.contains(where: { $0.hasPrefix(word) }) {
        Text("Bu başlangıç hiçbir ipucuna uymuyor.").font(.footnote)
      }
      Button(L("Hamleyi gönder · {0} puan", word.count)) { submit(.play(word)) }
        .primaryAction().disabled(!choices.contains(word))
      Button("Pas geç") { confirmPass = true }.frame(minHeight: 44)
        .confirmationDialog("Bu hamle 0 puan olacak.", isPresented: $confirmPass, titleVisibility: .visible) {
          Button("Pas geç") { submit(.pass) }
          Button("Vazgeç", role: .cancel) {}
        }
    }.panel().disabled(busy)
  }
}
