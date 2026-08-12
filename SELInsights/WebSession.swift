import Foundation
import Combine
import UIKit
import WebKit

@MainActor
final class WebSession: NSObject, ObservableObject {
    let webView: WKWebView
    @Published var isLoading = false
    @Published var canGoBack = false
    @Published var errorMessage: String?
    @Published var currentTitle = "SEL Insights"

    override init() {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .default()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.applicationNameForUserAgent = "SELInsights-iOS/1.0"
        webView = WKWebView(frame: .zero, configuration: configuration)
        super.init()
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.refreshControl = UIRefreshControl()
        webView.scrollView.refreshControl?.addTarget(self, action: #selector(refresh), for: .valueChanged)
    }

    func load(_ destination: Destination) {
        load(AppConfiguration.url(for: destination))
    }

    func load(_ url: URL) {
        errorMessage = nil
        webView.load(URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 30))
    }

    func start() {
        guard webView.url == nil else { return }
        load(.dashboard)
    }

    func goBack() {
        if webView.canGoBack { webView.goBack() }
    }

    @objc private func refresh() {
        errorMessage = nil
        webView.reload()
    }

    private func updateState() {
        isLoading = webView.isLoading
        canGoBack = webView.canGoBack
        currentTitle = webView.title?.trimmingCharacters(in: .whitespacesAndNewlines).nonEmpty ?? "SEL Insights"
        if !webView.isLoading { webView.scrollView.refreshControl?.endRefreshing() }
    }
}

extension WebSession: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        updateState()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        errorMessage = nil
        updateState()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        show(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        show(error)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping @MainActor @Sendable (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }
        if NavigationPolicy.isInternal(url) {
            decisionHandler(.allow)
            return
        }
        if NavigationPolicy.mayOpenExternally(url) {
            UIApplication.shared.open(url)
        }
        decisionHandler(.cancel)
    }

    private func show(_ error: Error) {
        let code = (error as NSError).code
        if code == NSURLErrorCancelled { return }
        errorMessage = "SEL Insights could not load. Check your connection and try again."
        updateState()
    }
}

extension WebSession: WKUIDelegate {
    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        if NavigationPolicy.isInternal(url) { load(url) }
        else if NavigationPolicy.mayOpenExternally(url) { UIApplication.shared.open(url) }
        return nil
    }
}

private extension String {
    var nonEmpty: String? { isEmpty ? nil : self }
}
