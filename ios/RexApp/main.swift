import UIKit
import WebKit

// Rex 原生壳:全屏 WKWebView 加载 rex.jane77u.gq,
// 网页切主题时通过注入脚本通知原生层,同步状态栏文字黑白。

final class ViewController: UIViewController, WKScriptMessageHandler, WKNavigationDelegate {
    private var webView: WKWebView!
    private var darkTheme = false {
        didSet { setNeedsStatusBarAppearanceUpdate() }
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        darkTheme ? .lightContent : .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default() // 登录 cookie 持久保存
        config.allowsInlineMediaPlayback = true

        // 监听网页主题:html 元素 class 变化或 theme-color meta 变化时上报
        let script = """
        (function(){
          function report(){
            var dark = document.documentElement.classList.contains('dark');
            window.webkit.messageHandlers.theme.postMessage(dark);
          }
          new MutationObserver(report).observe(document.documentElement,
            {attributes:true, attributeFilter:['class']});
          document.addEventListener('DOMContentLoaded', report);
          report();
        })();
        """
        let userScript = WKUserScript(source: script,
                                      injectionTime: .atDocumentEnd,
                                      forMainFrameOnly: true)
        config.userContentController.addUserScript(userScript)
        config.userContentController.add(self, name: "theme")

        webView = WKWebView(frame: view.bounds, configuration: config)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        view.addSubview(webView)

        if let url = URL(string: "https://rex.jane77u.gq/") {
            webView.load(URLRequest(url: url))
        }
    }

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        if message.name == "theme", let dark = message.body as? Bool {
            darkTheme = dark
            view.backgroundColor = dark
                ? UIColor(red: 0x13/255, green: 0x13/255, blue: 0x18/255, alpha: 1)
                : UIColor(red: 0xf2/255, green: 0xf2/255, blue: 0xf6/255, alpha: 1)
        }
    }

    // 站外链接交给系统浏览器打开,站内链接留在 App 里
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url,
           let host = url.host,
           host != "rex.jane77u.gq",
           navigationAction.navigationType == .linkActivated {
            UIApplication.shared.open(url)
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = ViewController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv,
                  nil, NSStringFromClass(AppDelegate.self))
