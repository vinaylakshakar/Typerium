//
//  AppManager.swift
//  HelpingHand
//
//  Created by Mohit Goyal on 20/09/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import UIKit
import FirebaseAuth
import GoogleSignIn
import FBSDKLoginKit
import AuthenticationServices
import CryptoKit
import SwiftyJSON
import SDWebImage
import UIImageView_Letters

class AppManager {
    static let shared = AppManager()
    
    let userDefaults = UserDefaults.standard
    
    // MARK: App level variables
    var deviceUniqueKey: String!
    var isSubscriptionActive: Bool = false
    
    var isUserLoggedIn: Bool { return UserDefaults.standard.bool(forKey: _isUserLoggedIn) }
    var currentUserLoginType: String { return UserDefaults.standard.string(forKey: _loginType) ?? "" }
//    var TERMS_OF_USE_URL: String { return AppInfoViewModel.termsAndConditionsUrl ?? "" }
//    var PRIMVACY_POLICY_URL: String { return AppInfoViewModel.privacyPolicyUrl ?? "" }
    
    // Unhashed nonce.
    var currentNonce: String?
    
    // MARK:
    // MARK: Login
    func loginUser() {
//        guard !UserInfoViewModel.isBlocked else {
//            ErrorHandler.alertWithError(message: "ID_USER_BLOCKED_MSG".localized)
//            return
//        }
//
//        setUserLogin(state: true)
//        AppLaunch.presentTabBarView()
    }
    
    func setUserLogin(state: Bool) {
        UserDefaults.standard.set(state, forKey: _isUserLoggedIn)
        UserDefaults.standard.synchronize()
    }
    
    func setLoginType(_ type: String) {
        UserDefaults.standard.set(type, forKey: _loginType)
        UserDefaults.standard.synchronize()
    }
    
    func setImageUsingUrl(avtarImage : UIImageView , imageUrl : String){
        avtarImage.sd_imageIndicator = SDWebImageActivityIndicator.white
        //        if let url = imageUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed){
        avtarImage.sd_setImage(with: URL(string: imageUrl))
        //        }
    }
    
    func setProfileImage(imageView: UIImageView) {
        imageView.image = UIImage(named: "defaultProfile")
        if let urlStr = UserInfoViewModel.profilePicUrl, !urlStr.isEmpty {
            imageView.sd_setImage(with: URL(string: urlStr))
        }else if !UserInfoViewModel.firstName.isEmpty{
            imageView.setImageWith(UserInfoViewModel.firstName, color: UIColor(named: "profileBackground"), circular:true)
        }else if !UserInfoViewModel.email.isEmpty{
            imageView.setImageWith(UserInfoViewModel.email, color: UIColor(named: "profileBackground"), circular:true)
        }
    }
    
    func checkSubscriptionStatus(block: @escaping (Bool) -> Void) {
        isSubscriptionActive = false
        guard UserInfoViewModel.selectedSubscription != .none else {
            block(isSubscriptionActive)
            return
        }
        
        IAPController.shared.isSubscriptionActive(productIdentifier: UserInfoViewModel.selectedSubscription.rawValue) { (isActive) in
            self.isSubscriptionActive = isActive
            block(self.isSubscriptionActive)
        }
        
    }
}

// MARK:
// MARK: Logout
extension AppManager {
    func logoutUser() {
        logoutFromSocialMedia()
        logoutFromFB()
        
        clearSavedData()
        
        AppLaunch.presentWalkThrough()
    }
    
    func logoutFromFB() {
        let firebaseAuth = Auth.auth()
        do {
          try firebaseAuth.signOut()
        } catch let signOutError as NSError {
          print ("Error signing out: %@", signOutError)
        }
    }
    
    func logoutFromSocialMedia() {
        if currentUserLoginType == LoginType.GOOGLE.rawValue {
            GIDSignIn.sharedInstance().signOut()
        } else if currentUserLoginType == LoginType.GOOGLE.rawValue {
            LoginManager().logOut()
        }
    }
    
    func clearSavedData() {
        setUserLogin(state: false)
        userDefaults.removeObject(forKey: _CREATION_MODEL_INFO)
        userDefaults.synchronize()
        _USER_INFO.resetProfileData()
    }
}

//Social Login Handling
extension AppManager {
    // MARK: Social Login | Apple
    func signInWithAppleButtonPressed(vc: UIViewController) {
        if #available(iOS 13.0, *) {
            let nonce = randomNonceString()
            currentNonce = nonce
            
            let authorizationAppleIDProvider = ASAuthorizationAppleIDProvider()
            let authorizationRequest = authorizationAppleIDProvider.createRequest()
            authorizationRequest.requestedScopes = [.fullName, .email]
            authorizationRequest.nonce = sha256(nonce)
            
            let authorizationController = ASAuthorizationController(authorizationRequests: [authorizationRequest])
            authorizationController.presentationContextProvider = vc as? ASAuthorizationControllerPresentationContextProviding
            authorizationController.delegate = _APP_DELEGATE
            authorizationController.performRequests()
        } else {
            // Fallback on earlier versions
        }
    }
    
    private func randomNonceString(length: Int = 32) -> String {
      precondition(length > 0)
      let charset: Array<Character> =
          Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
      var result = ""
      var remainingLength = length

      while remainingLength > 0 {
        let randoms: [UInt8] = (0 ..< 16).map { _ in
          var random: UInt8 = 0
          let errorCode = SecRandomCopyBytes(kSecRandomDefault, 1, &random)
          if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
          }
          return random
        }

        randoms.forEach { random in
          if remainingLength == 0 {
            return
          }

          if random < charset.count {
            result.append(charset[Int(random)])
            remainingLength -= 1
          }
        }
      }

      return result
    }
    
    @available(iOS 13, *)
    private func sha256(_ input: String) -> String {
      let inputData = Data(input.utf8)
      let hashedData = SHA256.hash(data: inputData)
      let hashString = hashedData.compactMap {
        return String(format: "%02x", $0)
      }.joined()

      return hashString
    }
    
    // MARK: Social Login | Google
    func googleLoginBtnPressedOn(vc: UIViewController) {
        GIDSignIn.sharedInstance().delegate = _APP_DELEGATE
        GIDSignIn.sharedInstance()?.presentingViewController = vc
        GIDSignIn.sharedInstance()?.restorePreviousSignIn()
        
        GIDSignIn.sharedInstance().signIn()
    }
    
    // MARK: Social Login | Facebook
    func facebookLoginBtnPressedOn(vc: UIViewController) {
        let fbLoginManager : LoginManager = LoginManager()
        fbLoginManager.logIn(permissions: ["email"], from: vc) { (result, error) -> Void in
            guard error == nil else {
                _APP_ALERT.popAlert(message: "LOGIN_FAILED".localized, messageType: .error, alertScreenType: .None)
                return
            }
            
            // let fbloginresult : LoginManagerLoginResult = result!
            // if user cancel the login
            if (result?.isCancelled)! {
                _APP_ALERT.popAlert(message: "LOGIN_FAILED".localized, messageType: .error, alertScreenType: .None)
                return
            }
            
            guard let accessToken = AccessToken.current else {
                _APP_ALERT.popAlert(message: "INVALID_FB_TOKEN".localized, messageType: .error, alertScreenType: .None)
                return
            }
            
            let credential = FacebookAuthProvider.credential(withAccessToken: accessToken.tokenString)
            self.getFBUserData(creds: credential)
        }
    }
    
    func getFBUserData(creds: AuthCredential){
        GraphRequest(graphPath: "me", parameters: ["fields": "id, name, first_name, last_name, picture.type(large), email"]).start(completionHandler: { (connection, result, error) -> Void in
            if (error == nil){
                guard let userInfo = result as? [String: Any] else {
                    _APP_ALERT.popAlert(message: "LOGIN_FAILED".localized, messageType: .error, alertScreenType: .None)
                    return
                }
                
                let email = userInfo["email"] as? String
                let firstName = userInfo["first_name"] as? String
                let lastName = userInfo["last_name"] as? String
                var profilePicUrl: String? = nil
                if let fbUserId = userInfo["id"] as? String {
                    profilePicUrl = "http://graph.facebook.com/\(fbUserId)/picture?type=large"
                }
                
                var registerVM = RegisterViewModel()
                registerVM.firstName = firstName
                registerVM.lastName = lastName
                registerVM.email = email ?? ""
                registerVM.loginType = LoginType.FACEBOOK.rawValue
                if profilePicUrl != nil {
                    registerVM.profilePicUrl = [profilePicUrl!]
                }
                registerVM.authCredential = creds
                
                guard let userId = userInfo["id"] as? String else {
                    _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
                    return
                }
                registerVM.userId = userId
                
                guard let emailString = email, emailString.isValidEmail() else {
                    self.fbLoginWithOutEmail(regVM: registerVM)
                    return
                }
                
                registerVM.isEmailVerified = true
                self.registerFBUser(registerVM: registerVM)
            }
        })
    }
    
    func fbLoginWithOutEmail(regVM: RegisterViewModel) {
        var registerVM = regVM
        
        Utils.showLoader()
        registerVM.loginWithFacebook { (isSuccess, messageStr) in
            DispatchQueue.main.async {
                guard isSuccess else {
                    Utils.hideLoader()
                    _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
                    return
                }
                
                registerVM.getUserData(userId: registerVM.userId!) { (isSuccess, data, message) in
                    DispatchQueue.main.async {
                        Utils.hideLoader()
                        guard let userInfo = data as? UserProfileInfoModel else {
                            registerVM.isEmailVerified = false
                            self.pushGetEmailVC(registerVM: registerVM)
                            return
                        }
                        
                        if let userEmail = userInfo.email, userEmail.count > 0 {
                            let json = JSON(userInfo.createDic()!)
                            _USER_INFO.setProfileData(json: json, isSaveInPref: true)
                            AppLaunch.presentPostLogin()
                        } else {
                            _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
                        }
                    }
                }
            }
        }
    }
    
    func registerFBUser(registerVM: RegisterViewModel) {
        Utils.showLoader()
        registerVM.loginWithFacebook { (isSuccess, messageStr) in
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
    
    func pushGetEmailVC(registerVM: RegisterViewModel) {
        LoginManager().logOut()
        
        let socialVC = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "RegisterWithSocialVC") as! RegisterWithSocialVC
        socialVC.registerVM = registerVM
        UIApplication.topViewController()?.navigationController?.pushViewController(socialVC, animated: true)
    }
}

// MARK:
// MARK: T&C and Privacy Policy
extension AppManager {
    func openTermsOfUseOn(vc: UIViewController) {
        //        let urlStr = _APP_MANAGER.TERMS_OF_USE_URL
        //        guard urlStr.count > 0 else {
        //            return
        //        }
        //
        //        guard URL(string: urlStr) != nil else {
        //            return
        //        }
        //
        //        let onlineFeatureVC = _APP_MANAGER.mainStoryboard.instantiateViewController(withIdentifier: ONLINE_FEATURE_VIEW_CONTROLLER) as! OnlineFeatureViewController
        //        onlineFeatureVC.strTitle = "ID_TERMS_OF_USE_LABEL".localized
        //        onlineFeatureVC.strLoadUrl = urlStr
        //        vc.present(onlineFeatureVC, animated: true, completion: nil)
    }
    
    func openPrivacyPolicyOn(vc: UIViewController) {
        //        let urlStr = _APP_MANAGER.PRIMVACY_POLICY_URL
        //        guard urlStr.count > 0 else {
        //            return
        //        }
        //
        //        guard URL(string: urlStr) != nil else {
        //            return
        //        }
        //
        //        let onlineFeatureVC = _APP_MANAGER.mainStoryboard.instantiateViewController(withIdentifier: ONLINE_FEATURE_VIEW_CONTROLLER) as! OnlineFeatureViewController
        //        onlineFeatureVC.strTitle = "ID_PRIVACY_POLICY_LABEL".localized
        //        onlineFeatureVC.strLoadUrl = urlStr
        //        vc.present(onlineFeatureVC, animated: true, completion: nil)
    }
}

extension AppManager{
    func checkDraftedCreation() -> UserCreationsModel?{
        guard let creationModel = UserCreationsModel.retriveModelFromPref() else {
            return nil
        }
        userDefaults.removeObject(forKey: _CREATION_MODEL_INFO)
        userDefaults.synchronize()
        return creationModel
    }
    
    func pushVc(vc: UIViewController, navVc: UINavigationController?) {
        let transition = CATransition()
        transition.duration = 0.5
        transition.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        transition.type = .moveIn
        transition.subtype = .fromTop
        navVc?.view.layer.add(transition, forKey: kCATransition)
        navVc?.pushViewController(vc, animated: false)
    }
}
