import SwiftUI

/// The link owns the entire row, including its accessory and optional explanation.
struct StudyMenuLabel: View {
  let title: String
  let icon: String
  var detail: String? = nil

  var body: some View {
    Label {
      VStack(alignment: .leading, spacing: 3) {
        Text(LocalizedStringKey(title)).font(.body.weight(.medium))
        if let detail {
          Text(LocalizedStringKey(detail)).font(.subheadline).foregroundStyle(.secondary)
        }
      }.fixedSize(horizontal: false, vertical: true)
    } icon: {
      Image(systemName: icon).symbolRenderingMode(.hierarchical).foregroundStyle(.indigo)
    }.accessibilityElement(children: .combine)
  }
}

struct StudyHub: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  private var completed: Int {
    Mission.everyday.filter { store.book.stamps?[$0.id] != nil }.count
  }

  var body: some View {
    List {
      Section("Günlük Almanca") {
        NavigationLink {
          Library()
        } label: {
          StudyMenuLabel(title: "Kartlar", icon: "rectangle.stack.fill")
        }
        NavigationLink {
          PhraseLibrary(track: track)
        } label: {
          StudyMenuLabel(title: "Kalıp cümleler", icon: "quote.bubble.fill")
        }
        NavigationLink {
          News(track: track)
        } label: {
          StudyMenuLabel(title: "Nachrichten", icon: "newspaper.fill")
        }
        NavigationLink {
          EverydayDialogues()
        } label: {
          LabeledContent {
            Text(verbatim: "\(completed) / \(Mission.everyday.count)").monospacedDigit()
          } label: {
            StudyMenuLabel(title: "Günlük diyaloglar", icon: "person.2.fill")
          }
        }
      }
      Section {
        NavigationLink {
          ExamShelf(track: track)
        } label: {
          StudyMenuLabel(title: "Deneme sınavları", icon: "doc.text.magnifyingglass")
        }
        ForEach(Skill.allCases, id: \.self) { skill in
          NavigationLink {
            SkillDestination(skill: skill, track: track)
          } label: {
            StudyMenuLabel(title: skill.rawValue, icon: skill.icon, detail: skill.info)
          }
        }
        if let plan = Mission.planning {
          NavigationLink {
            MissionView(mission: plan)
          } label: {
            StudyMenuLabel(title: plan.title, icon: "calendar.badge.clock")
          }
        }
        if track.level == .A1 {
          NavigationLink {
            BasicExam()
          } label: {
            StudyMenuLabel(title: "Start Deutsch · A1", icon: "person.text.rectangle")
          }
        }
      } header: {
        Text(L("Sınav çalışması") + " · " + track.name)
      }
    }.studyList().navigationTitle("Çalışma")
  }
}

private struct EverydayDialogues: View {
  @EnvironmentObject private var store: StudyStore
  var body: some View {
    List(Mission.everyday) { mission in
      NavigationLink {
        MissionView(mission: mission)
      } label: {
        HStack {
          Label(topicTitle(mission.title), systemImage: mission.icon)
          if store.book.stamps?[mission.id] != nil {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(.teal)
              .accessibilityLabel("Tamamlandı")
          }
        }
      }
    }.studyList().navigationTitle("Günlük diyaloglar")
  }
}
