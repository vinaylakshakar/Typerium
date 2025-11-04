//
//  UIApplicationExtended.swift
//  eLibrary
//
//  Created by Mohit Goyal on 13/03/17.
//  Copyright © 2017 Magic Software Pvt. Ltd. All rights reserved.
//

import UIKit

extension UIApplication {
    
    class func topViewController(base: UIViewController? = _APP_DELEGATE.window?.rootViewController) -> UIViewController? {

        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }

        if let tab = base as? UITabBarController {
            if let selected = tab.selectedViewController {
                return topViewController(base: selected)
            }
        }

        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }

        return base
    }
}
