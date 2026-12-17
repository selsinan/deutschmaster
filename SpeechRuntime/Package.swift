// swift-tools-version: 5.9
import PackageDescription

let package = Package(
  name: "SpeechRuntime",
  platforms: [.iOS(.v17)],
  products: [.library(name: "SpeechRuntime", targets: ["SpeechRuntime"])],
  targets: [
    .binaryTarget(
      name: "whisper",
      url:
        "https://github.com/ggml-org/whisper.cpp/releases/download/v1.8.7/whisper-v1.8.7-xcframework.zip",
      checksum: "501076a091bf4b2d76ec92df9dd13278382dfb266b82bbd438c210a21c10b84c"),
    .target(name: "SpeechRuntime", dependencies: ["whisper"]),
  ]
)
