import SwiftUI
import WebKit

// A part of the website shown inside the app. The site leaves out its own header and menu when it is opened this way.
// A link that leaves Blythe Local, or asks for a new window, opens in the browser.
struct WebPage: UIViewRepresentable {
    var page = ""
    var address = ""   // a whole address, used in place of a page of the site

    func makeCoordinator() -> Guide { Guide() }

    func makeUIView(context: Context) -> WKWebView {
        // The app's sign-in goes to the site's own pages, so nobody signs in twice. Signing out of the app signs these pages out too.
        let key = Keychain.read("memberKey")
        let safe = key.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" } ? key : ""
        let host = Site.base.host ?? ""
        let script = "try{if(location.hostname==='" + host + "'){var k='" + safe + "';if(k){localStorage.setItem('bl_rv',JSON.stringify(k));localStorage.setItem('bl_app','1');}else if(localStorage.getItem('bl_app')){localStorage.setItem('bl_rv','\"\"');localStorage.removeItem('bl_app');}}}catch(e){}"
        // The website's own pages follow the language chosen in the app.
        let choice = UserDefaults.standard.string(forKey: "appLang") ?? ""
        let language = choice == "es" || choice == "en" ? "try{if(location.hostname==='" + host + "')localStorage.setItem('bl_lang',JSON.stringify('" + choice + "'));}catch(e){}" : ""
        let setup = WKWebViewConfiguration()
        setup.userContentController.addUserScript(WKUserScript(source: script + language, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        let view = WKWebView(frame: .zero, configuration: setup)
        view.navigationDelegate = context.coordinator
        view.uiDelegate = context.coordinator
        view.isOpaque = false
        view.backgroundColor = UIColor(Look.page)
        view.scrollView.contentInset.bottom = Look.barRoom   // the last line must clear the bar along the bottom
        if let url = URL(string: address.isEmpty ? Site.base.absoluteString + "/?app=1#" + page : address) { view.load(URLRequest(url: url)) }
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    @MainActor final class Guide: NSObject, WKNavigationDelegate, WKUIDelegate {
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
            if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url, url.host != Site.base.host {
                _ = await UIApplication.shared.open(url)
                return .cancel
            }
            return .allow
        }

        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { UIApplication.shared.open(url) }
            return nil
        }
    }
}

// One of the website's sections as a whole tab of the app. The page has its own way back to the section's first screen.
struct WebTab: View {
    let page: String
    @EnvironmentObject var account: Account

    var body: some View {
        WebPage(page: page)
            .id(account.key)   // signing in or out loads the page again as that person
            .ignoresSafeArea(edges: .bottom)
            .background(Look.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
    }
}
