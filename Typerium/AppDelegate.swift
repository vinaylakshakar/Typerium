//
//  AppDelegate.swift
//  Typerium
//
//  Created by Admin on 18/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseAuth
import GoogleSignIn
import FirebaseAuth
//import UserNotifications
import FBSDKCoreKit
//import FirebaseMessaging
import IQKeyboardManagerSwift
import SwiftyJSON
import AuthenticationServices
import SideMenu
import FirebaseCrashlytics

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        IQKeyboardManager.shared.enable = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        IQKeyboardManager.shared.disabledDistanceHandlingClasses.append(AddTextVC.self)
        IQKeyboardManager.shared.disabledToolbarClasses.append(AddTextVC.self)
        
        setupFirebase()
        AppSetup.initializeApp()
        AppLaunch.setupAppLaunch()
        
        setSideMenuController()
        return true
    }
    
    func setSideMenuController() {
        SideMenuManager.default.leftMenuNavigationController = UIStoryboard(name: AppStoryboard.Menu.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LeftMenuNavigationController") as? SideMenuNavigationController
        SideMenuManager.default.leftMenuNavigationController?.statusBarEndAlpha = 0
        SideMenuManager.default.leftMenuNavigationController?.presentationStyle = .menuSlideIn
        SideMenuManager.default.leftMenuNavigationController?.menuWidth = 300
    }
    
    func setupFirebase() {
        FirebaseApp.configure()
        setUpGoogleLogin()
    }
    
    func setUpGoogleLogin() {
        GIDSignIn.sharedInstance().clientID = FirebaseApp.app()?.options.clientID
        GIDSignIn.sharedInstance().delegate = self
    }
    
    private func setupAppleIDCredentialObserver() {
//        if #available(iOS 13.0, *) {
//            guard UserInfoViewModel.loginType == LoginType.APPLE.rawValue else {
//                return
//            }
//
//            guard let userId = UserInfoViewModel.userId else {
//                return
//            }
//
//            let authorizationAppleIDProvider = ASAuthorizationAppleIDProvider()
//            authorizationAppleIDProvider.getCredentialState(forUserID: userId) { (credentialState: ASAuthorizationAppleIDProvider.CredentialState, error: Error?) in
//                if let error = error {
//                    print(error)
//                    // Something went wrong check error state
//                    return
//                }
//
//                switch (credentialState) {
//                case .authorized:
//                    //User is authorized to continue using your app
//                    break
//                case .revoked:
//                    //User has revoked access to your app
//                    break
//                case .notFound:
//                    //User is not found, meaning that the user never signed in through Apple ID
//                    break
//                default: break
//                }
//            }
//        } else {
//            // Fallback on earlier versions
//            //Nothing
//        }
    }
    
    func setupPushNotifications(_ application: UIApplication) {
//        Messaging.messaging().delegate = self as MessagingDelegate
//
//        UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
//
//        let authOptions: UNAuthorizationOptions = [.alert, .sound]
//        UNUserNotificationCenter.current().requestAuthorization(
//            options: authOptions,
//            completionHandler: {(granted, error) in
//                print("Permission granted: \(granted)")
//        })
//
//        application.registerForRemoteNotifications()
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        if url.absoluteString.contains("fb2850865718365393") {
            let handled: Bool = (ApplicationDelegate.shared.application(app, open: url, options: options))
            return handled
        }
        else {
            return GIDSignIn.sharedInstance().handle(url)
        }
    }
    
    
}

//extension AppDelegate : UNUserNotificationCenterDelegate {
//    // Receive displayed notifications for iOS 10 devices.
//    func userNotificationCenter(_ center: UNUserNotificationCenter,
//                                willPresent notification: UNNotification,
//                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
//        let json = JSON(notification.request.content.userInfo)
////        let shouldShowNotification = NotificationHandler.handleWillPresentNotification(json)
//
////        if shouldShowNotification {
////            completionHandler([.alert, .sound])
////        }
//
//        //Presentation options
//        completionHandler([])
//    }
//
//    func userNotificationCenter(_ center: UNUserNotificationCenter,
//                                didReceive response: UNNotificationResponse,
//                                withCompletionHandler completionHandler: @escaping () -> Void) {
//        let json = JSON(response.notification.request.content.userInfo)
////        NotificationHandler.handleRemoteNotification(json)
//
//        completionHandler()
//    }
//}

//extension AppDelegate : MessagingDelegate {
//    // [START refresh_token]
//    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String) {
//        print("Firebase registration token: \(fcmToken)")
//
////        if UserInfoViewModel.fcmToken == nil || fcmToken != UserInfoViewModel.fcmToken! {
////            UserDefaults.standard.set(fcmToken, forKey: _fcmToken)
////            UserDefaults.standard.synchronize()
////
////            guard _APP_MANAGER.isUserLoggedIn else {
////                return
////            }
////
////            _firebase.updateToken(tokenStr: fcmToken)
////        }
//    }
//}

extension AppDelegate: GIDSignInDelegate {
    func sign(_ signIn: GIDSignIn!, present viewController: UIViewController!) {
        let topVC: UIViewController! = UIApplication.topViewController()
        topVC.present(viewController, animated: true, completion: nil)
    }
    
    func sign(_ signIn: GIDSignIn!, dismiss viewController: UIViewController!) {
        let topVC: UIViewController! = UIApplication.topViewController()
        topVC.dismiss(animated: true, completion: nil)
    }
    
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error?) {
        if let error = error {
            print("\(error.localizedDescription)")
            return
        }
        
        guard let authentication = user.authentication else { return }
        let credential = GoogleAuthProvider.credential(withIDToken: authentication.idToken,
                                                       accessToken: authentication.accessToken)
        
        //        let userId = user.userID                  // For client-side use only!
        //        let idToken = user.authentication.idToken // Safe to send to the server
        //        let fullName = user.profile.name
        
        var picUrlStr = ""
        if user.profile.hasImage {
            let dimension = round(200*200)
            picUrlStr = user.profile.imageURL(withDimension: UInt(dimension))?.absoluteString ?? ""
        }
        
        let givenName = user.profile.givenName
        let familyName = user.profile.familyName
        if let email = user.profile.email {
            var registerVM = RegisterViewModel()
            registerVM.firstName = givenName ?? ""
            registerVM.lastName = familyName ?? ""
            registerVM.email = email
            registerVM.loginType = LoginType.GOOGLE.rawValue
            registerVM.profilePicUrl = [picUrlStr]
            registerVM.authCredential = credential
            
            Utils.showLoader()
            registerVM.loginWithGoogle { (isSuccess, messageStr) in
                DispatchQueue.main.async {
                    Utils.hideLoader()
                    guard isSuccess else {
                        _APP_ALERT.popAlert(message: messageStr, messageType: .error, alertScreenType: .None)
                        return
                    }
                    
                    AppLaunch.presentPostLogin()
                }
            }
        }
        else {
            _APP_ALERT.popAlert(message: "LOGIN_FAILED".localized, messageType: .error, alertScreenType: .None)
        }
    }
    
    func sign(_ signIn: GIDSignIn!, didDisconnectWith user: GIDGoogleUser!, withError error: Error!) {
        // Perform any operations when the user disconnects from app here.
        // ...
    }
}

extension AppDelegate: ASAuthorizationControllerDelegate {
    @available(iOS 13.0, *)
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            return
        }
        guard let nonce = _APP_MANAGER.currentNonce else {
            fatalError("Invalid state: A login callback was received, but no login request was sent.")
        }
        guard let appleIDToken = appleIDCredential.identityToken else {
            print("Unable to fetch identity token")
            _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
            return
        }
        guard let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            print("Unable to serialize token string from data: \(appleIDToken.debugDescription)")
            _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
            return
        }
        // Initialize a Firebase credential.
        let credential = OAuthProvider.credential(withProviderID: "apple.com", idToken: idTokenString, rawNonce: nonce)
        
        var registerVM = RegisterViewModel()
        registerVM.userId = appleIDCredential.user
        print("User ID: \(appleIDCredential.user)")
        
        registerVM.email = ""
        if let userEmail = appleIDCredential.email {
            registerVM.email = userEmail
        }
        
        registerVM.firstName = ""
        registerVM.lastName = ""
        if let userGivenName = appleIDCredential.fullName?.givenName,
            let userFamilyName = appleIDCredential.fullName?.familyName {
            registerVM.firstName = userGivenName
            registerVM.lastName = userFamilyName
        }
        
        registerVM.loginType = LoginType.APPLE.rawValue
        registerVM.appleCredential = credential
        
        Utils.showLoader()
        registerVM.loginWithApple { (isSuccess, messageStr) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                guard isSuccess else {
                    _APP_ALERT.popAlert(message: messageStr, messageType: .error, alertScreenType: .None)
                    return
                }
                
                AppLaunch.presentPostLogin()
            }
        }
    }
    
    @available(iOS 13.0, *)
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("Authorization returned an error: \(error.localizedDescription)")
    }
}

extension AppDelegate {
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
        
       
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
        
        if let vcs = UIApplication.topViewController()?.navigationController?.viewControllers {
            let editVCArr = vcs.filter({$0.isKind(of: EditVC.self)})
            if let editVC = editVCArr.first as? EditVC {
                if !editVC.editVM.isBackgroundSetToColor{
                    Utils.saveImageInDocumentDirectory(image: editVC.editVM.backgroundImage) { (success, fileUrl) in
                        let creationModel = UserCreationsModel.create(vm: editVC.layOutModel, editVM: editVC.editVM, finalImageUrl: "", originalImageUrl: success ? fileUrl : nil)
                        creationModel.saveModelInPreference()
                    }
                }else{
                    let creationModel = UserCreationsModel.create(vm: editVC.layOutModel, editVM: editVC.editVM, finalImageUrl: "", originalImageUrl:  nil)
                    creationModel.saveModelInPreference()
                }
                
            }
        }
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
        
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
    
}
