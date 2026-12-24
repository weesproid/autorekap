import UIKit
import WebKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = ViewController()
        window?.makeKeyAndVisible()
        return true
    }
}

class ViewController: UIViewController, WKNavigationDelegate {
    var web: WKWebView!
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.059, green: 0.090, blue: 0.165, alpha: 1)
        let conf = WKWebViewConfiguration()
        conf.websiteDataStore = .default()
        conf.allowsInlineMediaPlayback = true
        web = WKWebView(frame: view.bounds, configuration: conf)
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.navigationDelegate = self
        web.allowsBackForwardNavigationGestures = true
        view.addSubview(web)
        let start = Bundle.main.object(forInfoDictionaryKey: "StartURL") as? String ?? ""
        if start.hasPrefix("http"), let u = URL(string: start) {
            web.load(URLRequest(url: u))
        } else if let u = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "www") {
            web.loadFileURL(u, allowingReadAccessTo: u.deletingLastPathComponent())
        }
    }
    func webView(_ w: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let u = action.request.url, let scheme = u.scheme,
           !["http", "https", "file", "about", "data", "blob"].contains(scheme) {
            UIApplication.shared.open(u)
            decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }
}
