import SwiftUI
import WebKit

// A part of the website shown inside the app. The site leaves out its own header and menu when it is opened this way.
// A link that leaves Blythe Local, or asks for a new window, opens in the browser.
struct WebPage: UIViewRepresentable {
    var page = ""
    var address = ""   // a whole address, used in place of a page of the site

    func makeCoordinator() -> Guide { Guide() }

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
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

    var body: some View {
        WebPage(page: page)
            .ignoresSafeArea(edges: .bottom)
            .background(Look.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
    }
}
