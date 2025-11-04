//
//  WebViewVC.swift
//  Typerium
//
//  Created by Admin on 20/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import WebKit

class WebViewVC: BaseVC {
    @IBOutlet weak var webView: WKWebView!
    var type : WebViewType = .Terms_Privacy
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = type.rawValue.localized
        switch type {
        case .Terms_Privacy:
            webView.load("http://18.130.101.98/register/privacy-policy.html")
        case .PRIVACY_POLICY:
            webView.load("http://typerium.appringer.com/privacy-policy")
        case .Security:
            webView.load("http://typerium.appringer.com/security")
        case .About:
            webView.load("http://typerium.appringer.com/about")
        default:
            webView.load("https://www.google.com/")
        }
        
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        setBackButton()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }

}

extension WKWebView {
    func load(_ urlString: String) {
        if let url = URL(string: urlString) {
            let request = URLRequest(url: url)
            load(request)
        }
    }
}
