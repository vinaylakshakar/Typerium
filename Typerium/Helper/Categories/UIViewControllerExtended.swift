//
//  UIViewControllerExtended.swift
//  LookrStylist
//
//  Created by Mohit Goyal on 17/03/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

extension UIViewController {
    
    var isModal: Bool {
        let presentingIsModal = presentingViewController != nil
        let presentingIsNavigation = navigationController?.presentingViewController?.presentedViewController == navigationController
        let presentingIsTabBar = tabBarController?.presentingViewController is UITabBarController
        
        return presentingIsModal || presentingIsNavigation || presentingIsTabBar || false
    }
    
}

extension UIViewController : NVActivityIndicatorViewable{
    func startNYLoader() {
        startAnimating(CGSize(width: 50, height: 50), type: NVActivityIndicatorType.ballRotateChase, color: UIColor(named: "textClr"), backgroundColor: UIColor.clear)
    }
    
    func stopNYLoader() {
        stopAnimating()
    }
}
