import Foundation

// Keep notes out of card payloads, archives, app preferences and device backups.
struct LocalCardNotes {
  let directory: URL
  static let shared = Self(
    directory: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("PrivateCardNotes", isDirectory: true))
  private func file(_ owner: String) -> URL {
    directory.appendingPathComponent(owner + ".json")
  }
  func read(_ owner: String) throws -> [String: String] {
    guard FileManager.default.fileExists(atPath: file(owner).path) else { return [:] }
    return try JSONDecoder().decode([String: String].self, from: Data(contentsOf: file(owner)))
  }
  func save(_ text: String, owner: String, key: String) throws {
    var notes = try read(owner)
    notes[key] = text.isEmpty ? nil : text
    var folder = directory
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    var metadata = URLResourceValues()
    metadata.isExcludedFromBackup = true
    try folder.setResourceValues(metadata)
    var options: Data.WritingOptions = [.atomic]
    #if os(iOS)
      options.insert(.completeFileProtection)
    #endif
    try JSONEncoder().encode(notes).write(to: file(owner), options: options)
  }
  func remove(_ owner: String) throws {
    if FileManager.default.fileExists(atPath: file(owner).path) {
      try FileManager.default.removeItem(at: file(owner))
    }
  }
}
