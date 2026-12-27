import SwiftUI
import Combine
import WebKit

enum EmbeddedSearchMode: String, Identifiable {
    case googleCities

    var id: String { rawValue }

    var title: String {
        "Google City Search"
    }

    func searchURL(for query: String) -> URL? {
        var components = URLComponents()
        components.scheme = "https"

        components.host = "www.google.com"
        components.path = "/search"
        components.queryItems = [
            URLQueryItem(name: "q", value: query.isEmpty ? "cities in India and around the world" : query)
        ]

        return components.url
    }
}

struct EmbeddedBrowserLaunch: Identifiable {
    let id = UUID()
    let mode: EmbeddedSearchMode
    let initialQuery: String
}

@MainActor
struct EmbeddedBrowserView: View {
    let mode: EmbeddedSearchMode
    let initialQuery: String
    let onSelection: () -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var browser: EmbeddedBrowserController

    init(mode: EmbeddedSearchMode, initialQuery: String, onSelection: @escaping () -> Void) {
        self.mode = mode
        self.initialQuery = initialQuery
        self.onSelection = onSelection
        _browser = StateObject(wrappedValue: EmbeddedBrowserController(mode: mode, initialQuery: initialQuery))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(spacing: 5) {
                    Text(mode.title)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(BrowserPalette.ink)
                    Text("Reference only. Return to Hangman and enter the final answer yourself.")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(BrowserPalette.plum)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 10)

                if browser.isLoading {
                    ProgressView(value: browser.progress)
                        .tint(BrowserPalette.plum)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 5)
                        .accessibilityLabel("Website loading")
                }

                if let message = browser.errorMessage {
                    HStack(spacing: 12) {
                        Text(message)
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(BrowserPalette.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Button("Try again") {
                            onSelection()
                            browser.reloadSearch()
                        }
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(BrowserPalette.plum)
                    }
                    .padding(12)
                    .background(BrowserPalette.ivory, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                }

                BrowserWebContent(browser: browser)
                    .background(.white)

                HStack(spacing: 18) {
                    browserControl("Back", symbol: "chevron.left", enabled: browser.canGoBack) {
                        browser.goBack()
                    }
                    browserControl("Forward", symbol: "chevron.right", enabled: browser.canGoForward) {
                        browser.goForward()
                    }
                    browserControl("Reload", symbol: "arrow.clockwise", enabled: true) {
                        browser.reloadPage()
                    }
                    Spacer(minLength: 8)
                    Button {
                        onSelection()
                        dismiss()
                    } label: {
                        Label("Back to Hangman", systemImage: "arrow.uturn.backward")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(BrowserPalette.plum, in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.white)
            }
            .background(BrowserPalette.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear { browser.loadInitialSearch() }
    }

    private func browserControl(_ title: String, symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button {
            onSelection()
            action()
        } label: {
            Label(title, systemImage: symbol)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(enabled ? BrowserPalette.plum : BrowserPalette.plum.opacity(0.4))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(title)
    }
}

private enum BrowserPalette {
    static let ink = Color(red: 0.27, green: 0.18, blue: 0.34)
    static let plum = Color(red: 0.45, green: 0.30, blue: 0.53)
    static let ivory = Color(red: 1.00, green: 0.98, blue: 0.92)
    static let background = Color(red: 0.98, green: 0.95, blue: 0.97)
}

@MainActor
private final class EmbeddedBrowserController: NSObject, ObservableObject, WKNavigationDelegate {
    @Published private(set) var canGoBack = false
    @Published private(set) var canGoForward = false
    @Published private(set) var isLoading = false
    @Published private(set) var progress = 0.0
    @Published private(set) var errorMessage: String?

    let webView: WKWebView

    private let mode: EmbeddedSearchMode
    private let initialQuery: String
    private var hasLoadedInitialSearch = false
    private var progressObservation: NSKeyValueObservation?

    init(mode: EmbeddedSearchMode, initialQuery: String) {
        self.mode = mode
        self.initialQuery = initialQuery.trimmingCharacters(in: .whitespacesAndNewlines)

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()

        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            MainActor.assumeIsolated {
                self?.progress = webView.estimatedProgress
            }
        }
    }

    func loadInitialSearch() {
        guard !hasLoadedInitialSearch else { return }
        hasLoadedInitialSearch = true
        loadSearch()
    }

    func reloadSearch() {
        loadSearch()
    }

    func reloadPage() {
        errorMessage = nil
        webView.reload()
        refreshNavigationState()
    }

    func goBack() {
        guard webView.canGoBack else { return }
        webView.goBack()
        refreshNavigationState()
    }

    func goForward() {
        guard webView.canGoForward else { return }
        webView.goForward()
        refreshNavigationState()
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isLoading = true
        progress = max(progress, 0.05)
        errorMessage = nil
        refreshNavigationState()
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard navigationAction.targetFrame == nil else {
            decisionHandler(.allow)
            return
        }
        webView.load(navigationAction.request)
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isLoading = false
        progress = 1
        errorMessage = nil
        refreshNavigationState()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showFriendlyError(for: error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showFriendlyError(for: error)
    }

    private func loadSearch() {
        guard let url = mode.searchURL(for: initialQuery) else {
            errorMessage = "This search could not be opened. You can still enter the answer manually in Hangman."
            return
        }
        errorMessage = nil
        progress = 0
        isLoading = true
        webView.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30))
    }

    private func showFriendlyError(for error: Error) {
        let webError = error as NSError
        guard !(webError.domain == NSURLErrorDomain && webError.code == NSURLErrorCancelled) else { return }
        isLoading = false
        errorMessage = "This website couldn't be reached. Check your internet connection, or enter the answer manually in Hangman."
        refreshNavigationState()
    }

    private func refreshNavigationState() {
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
    }
}

@MainActor
private struct BrowserWebContent: UIViewRepresentable {
    let browser: EmbeddedBrowserController

    func makeUIView(context: Context) -> WKWebView {
        browser.webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) { }
}
