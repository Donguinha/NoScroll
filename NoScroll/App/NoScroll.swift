import SwiftUI
import WebKit

struct Filters: Hashable {
    var short: Bool
    var ads: Bool
    var trackers: Bool
    var suggestions = false
    var explore = "normal"
    var stories = true
    var autoplay = false
    var subscriptions = false

    var script: String {
        let options: [String: Any] = ["short": short, "ads": ads, "suggestions": suggestions,
            "explore": explore, "stories": stories, "autoplay": autoplay]
        let data = try! JSONSerialization.data(withJSONObject: options)
        return "const prefs = " + String(decoding: data, as: UTF8.self) + ";"
    }

    @MainActor func start(_ view: WKWebView, domain: String) {
        let path = subscriptions ? "/feed/subscriptions" : "/"
        let request = URLRequest(url: URL(string: "https://" + domain + path)!)
        var hosts = ads ? ["doubleclick.net", "googlesyndication.com", "googleadservices.com"] : []
        if trackers { hosts += ["google-analytics.com", "googletagmanager.com", "connect.facebook.net"] }
        guard !hosts.isEmpty else { view.load(request); return }
        let rules = hosts.map { host in
            ["trigger": ["url-filter": "^https://([^/]+\\.)?" + host.replacingOccurrences(of: ".", with: "\\.") + "/"],
             "action": ["type": "block"]]
        }
        let json = try! JSONSerialization.data(withJSONObject: rules)
        WKContentRuleListStore.default().compileContentRuleList(
            forIdentifier: "ns2-\(ads)-\(trackers)", encodedContentRuleList: String(decoding: json, as: UTF8.self)
        ) { [weak view] list, error in
            guard let view else { return }
            if let list { view.configuration.userContentController.add(list) }
            if let error { print(error.localizedDescription) }
            view.load(request)
        }
    }
}

@main
struct NoScrollApp: App {
    @AppStorage("reels") var reels = true
    @AppStorage("shorts") var shorts = true
    @AppStorage("igAds") var igAds = true
    @AppStorage("ytAds") var ytAds = true
    @AppStorage("suggestions") var suggestions = true
    @AppStorage("stories") var stories = true
    @AppStorage("explore") var explore = "search"
    @AppStorage("autoplay") var autoplay = true
    @AppStorage("subscriptions") var subscriptions = false
    @AppStorage("trackers") var trackers = false
    @State private var cacheStatus = "Limpar cache"

    var body: some Scene {
        WindowGroup {
            let ig = Filters(short: reels, ads: igAds, trackers: trackers, suggestions: suggestions,
                             explore: explore, stories: stories)
            let yt = Filters(short: shorts, ads: ytAds, trackers: trackers,
                             autoplay: autoplay, subscriptions: subscriptions)
            TabView {
                Browser(domain: "www.instagram.com", filters: ig).id(ig)
                    .tabItem { Label("Instagram", systemImage: "camera") }
                Browser(domain: "m.youtube.com", filters: yt).id(yt)
                    .tabItem { Label("YouTube", systemImage: "play.rectangle") }
                NavigationStack {
                    Form {
                        Section {
                            Toggle("Bloquear Reels", isOn: $reels)
                            Toggle("Ocultar anúncios", isOn: $igAds)
                            Toggle("Ocultar sugestões", isOn: $suggestions)
                            Toggle("Mostrar Stories", isOn: $stories)
                            Picker("Explorar", selection: $explore) {
                                Text("Somente pesquisa").tag("search")
                                Text("Sem vídeos").tag("photos")
                                Text("Normal").tag("normal")
                            }
                        } header: {
                            Label("Instagram", systemImage: "camera.fill").foregroundStyle(.pink)
                        } footer: {
                            Text("Alterar um filtro reabre a aba. Salve seus rascunhos antes.")
                        }
                        Section {
                            Toggle("Bloquear Shorts", isOn: $shorts)
                            Toggle("Ocultar anúncios", isOn: $ytAds)
                            Toggle("Desativar reprodução automática", isOn: $autoplay)
                            Toggle("Abrir em Inscrições", isOn: $subscriptions)
                        } header: {
                            Label("YouTube", systemImage: "play.rectangle.fill").foregroundStyle(.red)
                        } footer: {
                            Text("Alguns anúncios em vídeo podem continuar aparecendo.")
                        }
                        Section {
                            Toggle("Bloquear rastreadores conhecidos", isOn: $trackers)
                            Button {
                                cacheStatus = "Limpando…"
                                WKWebsiteDataStore.default().removeData(
                                    ofTypes: [WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeMemoryCache],
                                    modifiedSince: .distantPast) {
                                        cacheStatus = "Cache limpo"
                                    }
                            } label: { Label(cacheStatus, systemImage: "trash") }
                        } header: {
                            Label("Privacidade", systemImage: "shield.fill")
                        } footer: {
                            Text("Limpar o cache mantém os cookies de login. Se um site falhar, desative o bloqueio de rastreadores.")
                        }
                        LabeledContent("NoScroll", value: "0.2.0")
                    }.navigationTitle("Ajustes")
                }.tabItem { Label("Ajustes", systemImage: "gearshape") }
            }.tint(.teal)
        }
    }
}

struct Browser: UIViewRepresentable {
    let domain: String
    let filters: Filters

    func makeCoordinator() -> Delegate { Delegate(domain, filters.short) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.websiteDataStore = .default()
        if let url = Bundle.main.url(forResource: "filters", withExtension: "js"),
           let code = try? String(contentsOf: url, encoding: .utf8) {
            config.userContentController.addUserScript(WKUserScript(
                source: "(() => {" + filters.script + code + "})();", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        let refresh = UIRefreshControl()
        refresh.addTarget(context.coordinator, action: #selector(Delegate.refreshPage), for: .valueChanged)
        view.scrollView.refreshControl = refresh
        context.coordinator.browser = view
        filters.start(view, domain: domain)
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
