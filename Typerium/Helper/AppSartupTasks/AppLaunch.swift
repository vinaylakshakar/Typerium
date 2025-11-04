//
//  AppLaunch.swift
//  LookrStylist
//
//  Created by Mohit Goyal on 05/06/18.
//  Copyright © 2018 Mohit Goyal. All rights reserved.
//

import UIKit

class AppLaunch {
    
    // MARK:
    // MARK: Setup App on Launch
    class func setupAppLaunch() -> Void {
        setupAppRootView()
    }
    
    // MARK:
    // MARK: Set Root View
    class func setupAppRootView() -> Void {
        if _APP_MANAGER.isUserLoggedIn {
            let email = UserInfoViewModel.email
            _firebase.refreshUserData(email)
            _APP_MANAGER.checkSubscriptionStatus { (isActive) in
                
            }
            if email.count > 0 {
//                presentPostLogin()
                goToHomeScreen()
            }
        }
        else {
            presentWalkThrough()
        }
    }
    
    class func presentWalkThrough() -> Void {
        let walkThroughNavigationController = UIStoryboard(name: AppStoryboard.WalkThrough.rawValue, bundle: nil).instantiateViewController(withIdentifier: "WalkThroughNavVC") as! UINavigationController

        _APP_DELEGATE.window = UIWindow(frame: UIScreen.main.bounds)
        _APP_DELEGATE.window?.rootViewController = walkThroughNavigationController
        _APP_DELEGATE.window?.makeKeyAndVisible()
    }
    
    class func presentPostLogin(vc: UIViewController? = nil) -> Void {
        var nvc: UINavigationController!
        if _APP_MANAGER.isSubscriptionActive {
            let home = UIStoryboard(name: AppStoryboard.Home.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "HomeVC")  as! HomeVC
            nvc = UINavigationController(rootViewController: home)
            
            if let crationModel = _APP_MANAGER.checkDraftedCreation() {
                let editVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "EditVC")  as! EditVC
                guard let layoutId = crationModel.layoutId else {
                    return
                }
                
                guard let layoutInfoVM = LayoutsViewModel().getLayoutForId(layoutId) else {
                    return
                }
                
                editVC.layOutModel = layoutInfoVM
                editVC.editVM = editVC.prepareEditVM(editInfoModel: crationModel.editInfo, id: nil)
                editVC.isBackgroundResume = true
                nvc.viewControllers = [home,editVC]
            }
        } else {
            let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
            pro.isRootView = true
            nvc = UINavigationController(rootViewController: pro)
        }
        
        guard vc == nil else {
            vc!.view.window?.rootViewController = nvc
            vc!.view.window?.makeKeyAndVisible()
            return
        }

        _APP_DELEGATE.window = UIWindow(frame: UIScreen.main.bounds)
        _APP_DELEGATE.window?.rootViewController = nvc
        _APP_DELEGATE.window?.makeKeyAndVisible()
    }
    
    class func goToHomeScreen(vc: UIViewController? = nil) {
        var nvc: UINavigationController!
        let home = UIStoryboard(name: AppStoryboard.Home.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "HomeVC")  as! HomeVC
        nvc = UINavigationController(rootViewController: home)
        
        if let crationModel = _APP_MANAGER.checkDraftedCreation() {
            let editVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "EditVC")  as! EditVC
            guard let layoutId = crationModel.layoutId else {
                return
            }
            
            guard let layoutInfoVM = LayoutsViewModel().getLayoutForId(layoutId) else {
                return
            }
            
            editVC.layOutModel = layoutInfoVM
            editVC.editVM = editVC.prepareEditVM(editInfoModel: crationModel.editInfo, id: nil)
            editVC.isBackgroundResume = true
            nvc.viewControllers = [home,editVC]
        }
        guard vc == nil else {
            vc!.view.window?.rootViewController = nvc
            vc!.view.window?.makeKeyAndVisible()
            return
        }
        
        _APP_DELEGATE.window = UIWindow(frame: UIScreen.main.bounds)
        _APP_DELEGATE.window?.rootViewController = nvc
        _APP_DELEGATE.window?.makeKeyAndVisible()
    }
    
    class func presentLogin(vc: UIViewController? = nil) -> Void {
        let loginVC = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LogInVC")  as! LogInVC
        let nvc = UINavigationController(rootViewController: loginVC)
        
        guard vc == nil else {
            vc!.view.window?.rootViewController = nvc
            vc!.view.window?.makeKeyAndVisible()
            return
        }

        _APP_DELEGATE.window = UIWindow(frame: UIScreen.main.bounds)
        _APP_DELEGATE.window?.rootViewController = nvc
        _APP_DELEGATE.window?.makeKeyAndVisible()
    }
}
