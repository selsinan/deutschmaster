import AppKit
import PDFKit

// Original, labeled data for a local integration test. No publisher assets.
let words = [
  "der Keks", "das Buch", "die Schule", "der Tisch", "das Haus",
  "die Zeitung", "das Fenster", "der Stuhl", "der Garten", "die Tasche",
  "die Blume", "der Apfel", "das Brot", "die Lampe", "der Zug",
  "der Bahnhof", "die Wolke", "der Himmel", "das Wasser", "die Sonne",
  "das Zimmer", "der Hund", "die Katze", "die Stadt", "der Park",
  "die Reise", "der Brief", "das Papier", "die Karte", "der Kuchen"
]
let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let size = NSSize(width: 1100, height: 1300)
func draw(_ start: Int) {
  NSColor.white.setFill()
  NSRect(origin: .zero, size: size).fill()
  for i in 0..<10 {
    (words[start+i] as NSString).draw(at: NSPoint(x: 120, y: 1120 - i*110),
      withAttributes: [.font: NSFont.systemFont(ofSize: 54), .foregroundColor: NSColor.black])
  }
}
func image(_ start: Int) -> NSImage {
  let image = NSImage(size: size)
  image.lockFocus()
  draw(start)
  image.unlockFocus()
  return image
}
var box = CGRect(origin: .zero, size: size)
let pdf = CGContext(output.appendingPathComponent("text.pdf") as CFURL, mediaBox: &box, nil)!
pdf.beginPDFPage(nil)
NSGraphicsContext.current = NSGraphicsContext(cgContext: pdf, flipped: false)
draw(0)
NSGraphicsContext.current = nil
pdf.endPDFPage()
pdf.closePDF()
let scanned = PDFDocument()
scanned.insert(PDFPage(image: image(10))!, at: 0)
precondition(scanned.write(to: output.appendingPathComponent("scan.pdf")))
let data = NSBitmapImageRep(data: image(20).tiffRepresentation!)!
try data.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent("photo.png"))
try JSONEncoder().encode(words).write(to: output.deletingLastPathComponent().appendingPathComponent("expected.json"))
