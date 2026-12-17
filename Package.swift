// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "DeutschMaster", platforms: [.iOS(.v17), .macOS(.v12)],
  targets: [
    .target(
      name: "StudyCore", path: "App",
      exclude: [
        "Whisper-Licenses.txt", "Localizable.xcstrings", "InfoPlist.xcstrings", "Assets.xcassets",
        "PrivacyInfo.xcprivacy",
        "DeutschMaster.swift", "Mascot", "Views",
        "ViewModels",
      ], sources: ["Models", "Services"]),
    .testTarget(name: "StudyTests", dependencies: ["StudyCore"], path: "Tests"),
  ])
