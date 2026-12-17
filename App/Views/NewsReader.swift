import SwiftUI
import WebKit

struct NewsLink<Label: View>: View {
  let destination: URL
  @ViewBuilder let label: () -> Label
  @State private var reading = false
  var body: some View {
    Button {
      reading = true
    } label: {
      label()
    }
    .sheet(isPresented: $reading) { NewsReader(url: destination) }
  }
}

private struct NewsReader: View {
  let url: URL
  @Environment(\.dismiss) private var dismiss
  @StateObject private var page = ArticlePage()
  @State private var draft: Card?
  @State private var hint = false

  var body: some View {
    NavigationStack {
      ArticleBrowser(page: page, url: url)
        .navigationTitle(page.host.isEmpty ? url.host ?? "" : page.host)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .confirmationAction) { Button("Bitti") { dismiss() } }
          ToolbarItem(placement: .topBarLeading) {
            Button {
              page.web.goBack()
            } label: {
              Image(systemName: "chevron.left")
            }
            .disabled(!page.back).accessibilityLabel("Geri dön")
          }
          ToolbarItem(placement: .topBarLeading) {
            Button {
              page.web.goForward()
            } label: {
              Image(systemName: "chevron.right")
            }
            .disabled(!page.forward).accessibilityLabel("İleri")
          }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
          VStack(spacing: 8) {
            if page.failed {
              Button("Yeniden dene") { page.web.load(URLRequest(url: page.web.url ?? url)) }
            }
            if hint {
              Text("Metinden en fazla 70 karakter seç veya kopyalayıp yapıştır.").font(.footnote)
            }
            ViewThatFits(in: .horizontal) {
              HStack { actions }
              VStack { actions }
            }
          }.padding(12).frame(maxWidth: .infinity).background(.bar)
        }
    }.sheet(item: $draft) { CardEditor(draft: $0) }
  }
  @ViewBuilder private var actions: some View {
    Button {
      page.web.evaluateJavaScript(
        "window.getSelection().toString()", in: nil, in: WKContentWorld.defaultClient
      ) { result in
        if case .success(let value) = result { add(value as? String) } else { hint = true }
      }
    } label: {
      Label("Kartlara ekle", systemImage: "plus.rectangle")
    }.buttonStyle(.borderedProminent)
    PasteButton(payloadType: String.self) { add($0.first) }
  }
  private func add(_ selection: String?) {
    guard let selection, selection.count <= 100 else {
      hint = true
      return
    }
    let word = Lexicon.clean(selection)
    guard word.count <= 70, word.contains(where: \.isLetter) else {
      hint = true
      return
    }
    hint = false
    draft = Card(word: word, tr: "", context: page.web.url?.host)
  }
}

@MainActor
private final class ArticlePage: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate {
  @Published var back = false
  @Published var forward = false
  @Published var failed = false
  @Published var host = ""
  let web: WKWebView = {
    let config = WKWebViewConfiguration()
    config.websiteDataStore = .nonPersistent()
    let view = WKWebView(frame: .zero, configuration: config)
    view.allowsBackForwardNavigationGestures = true
    return view
  }()
  func webView(_ view: WKWebView, decidePolicyFor action: WKNavigationAction) async
    -> WKNavigationActionPolicy
  {
    let scheme = action.request.url?.scheme?.lowercased()
    if scheme == "https" || scheme == "http" { return .allow }
    if action.targetFrame?.isMainFrame == false && scheme == "about" { return .allow }
    return .cancel
  }
  func webView(
    _ view: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
    for action: WKNavigationAction, windowFeatures: WKWindowFeatures
  ) -> WKWebView? {
    if action.targetFrame == nil && action.navigationType == .linkActivated {
      view.load(action.request)
    }
    return nil
  }
  func webView(_ view: WKWebView, didCommit navigation: WKNavigation!) {
    failed = false
    host = view.url?.host ?? ""
    back = view.canGoBack
    forward = view.canGoForward
  }
  func webView(
    _ view: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!,
    withError error: Error
  ) {
    if (error as NSError).code != NSURLErrorCancelled { failed = true }
  }
  func webView(_ view: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
    failed = true
  }
}

private struct ArticleBrowser: UIViewRepresentable {
  let page: ArticlePage
  let url: URL
  func makeUIView(context: Context) -> WKWebView {
    page.web.navigationDelegate = page
    page.web.uiDelegate = page
    page.web.load(URLRequest(url: url))
    return page.web
  }
  func updateUIView(_ uiView: WKWebView, context: Context) {}
  static func dismantleUIView(_ uiView: WKWebView, coordinator: ()) {
    uiView.stopLoading()
    uiView.navigationDelegate = nil
    uiView.uiDelegate = nil
  }
}
