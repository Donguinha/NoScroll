import SwiftUI
import WebKit

@main
struct NoScrollApp: App {
    @AppStorage("reels") private var reels = true
    @AppStorage("shorts") private var shorts = true

    var body: some Scene {
        WindowGroup {
            TabView {
                Browser(domain: "www.instagram.com", filtering: reels)
                    .id(reels)
                    .tabItem { Label("Instagram", systemImage: "camera") }
                Browser(domain: "m.youtube.com", filtering: shorts)
                    .id(shorts)
                    .tabItem { Label("YouTube", systemImage: "play.rectangle") }
                NavigationStack {
                    Form {
                        Section {
                            Toggle("Bloquear Reels", isOn: $reels)
                            Toggle("Bloquear Shorts", isOn: $shorts)
                        } header: {
                            Text("Filtros")
                        } footer: {
                            Text("Alterar um filtro reabre a página inicial dessa aba. Salve seus rascunhos antes.")
                        }
                        Section("Privacidade") {
                            Text("Os filtros funcionam dentro do NoScroll. Os sites mantêm cookies neste app e podem limitar o login. Para sair, use o menu de cada site.")
                        }
                    }
                    .navigationTitle("Ajustes")
                }
                .tabItem { Label("Ajustes", systemImage: "gearshape") }
            }
            .tint(.teal)
        }
    }
}

struct Browser: UIViewRepresentable {
    let domain: String
    let filtering: Bool

    func makeCoordinator() -> Delegate { Delegate(domain, filtering) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.websiteDataStore = .default()
        if filtering, let url = Bundle.main.url(forResource: "filters", withExtension: "js"),
           let code = try? String(contentsOf: url, encoding: .utf8) {
            config.userContentController.addUserScript(WKUserScript(
                source: code, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Delegate.refreshPage), for: .valueChanged)
        view.scrollView.refreshControl = refresh
        context.coordinator.browser = view
        view.load(URLRequest(url: URL(string: "https://" + domain + "/")!))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    @MainActor
    final class Delegate: NSObject, WKNavigationDelegate {
        weak var browser: WKWebView?
        let instagram: Bool
        let enabled: Bool

        init(_ domain: String, _ enabled: Bool) {
            instagram = domain == "www.instagram.com"
            self.enabled = enabled
            super.init()
        }

        @objc func refreshPage() {
            browser?.reload()
            browser?.scrollView.refreshControl?.endRefreshing()
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard action.targetFrame?.isMainFrame != false else { return decisionHandler(.allow) }
            guard let url = action.request.url, url.scheme == "https", let host = url.host?.lowercased()
            else { return decisionHandler(.cancel) }
            let allowed = instagram ? ["instagram.com"] : ["youtube.com", "accounts.google.com", "consent.google.com"]
            guard allowed.contains(where: { host == $0 || host.hasSuffix("." + $0) })
            else { return decisionHandler(.cancel) }
            let parts = url.path.lowercased().split(separator: "/")
            let blocked = instagram
                ? (parts.first == "reel" || parts.first == "reels" || parts.dropFirst().first == "reels")
                : parts.first == "shorts"
            if enabled && blocked { return decisionHandler(.cancel) }
            if action.targetFrame == nil {
                decisionHandler(.cancel)
                webView.load(action.request)
                return
            }
            decisionHandler(.allow)
        }
    }
}
