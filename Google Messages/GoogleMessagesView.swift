import SwiftUI
import WebKit
import Combine

/// Small internal helper that satisfies WKNavigationDelegate (needs NSObject)
private final class Coordinator: NSObject, WKNavigationDelegate {}

/// Plain ObservableObject — no NSObject inheritance, no ambiguity
final class WebViewStore: ObservableObject {
    let webView: WKWebView
    private let coordinator = Coordinator()

    init() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // persistent cookies -> stays logged in

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = coordinator
        webView.customUserAgent =
            "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Safari/605.1.15"

        if let url = URL(string: "https://messages.google.com/web/conversations") {
            webView.load(URLRequest(url: url))
        }
    }

    func reload() { webView.reload() }
}

struct WebViewRepresentable: NSViewRepresentable {
    let webView: WKWebView
    func makeNSView(context: Context) -> WKWebView { webView }
    func updateNSView(_ nsView: WKWebView, context: Context) {}
}

struct GoogleMessagesView: View {
    @ObservedObject var store: WebViewStore
    var onHide: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button { store.webView.goBack() } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(!store.webView.canGoBack)

                Button { store.reload() } label: {
                    Image(systemName: "arrow.clockwise")
                }

                Spacer()

                Button {
                    NSWorkspace.shared.open(URL(string: "https://messages.google.com/web/conversations")!)
                } label: {
                    Image(systemName: "arrow.up.forward.square")
                }
                .help("Open in default browser")

                Button(action: onHide) {
                    Image(systemName: "chevron.down")
                }
                .help("Hide")

                Button { NSApp.terminate(nil) } label: {
                    Image(systemName: "power")
                }
                .help("Quit")
            }
            .padding(8)

            Divider()

            WebViewRepresentable(webView: store.webView)
        }
    }
}
