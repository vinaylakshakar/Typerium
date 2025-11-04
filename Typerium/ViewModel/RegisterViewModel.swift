//
//  RegisterViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 27/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import Firebase
import FirebaseAuth

struct RegisterViewModel {
    var firstName: String?
    var lastName: String?
    var email: String?
    var password: String?
    var loginType: String = LoginType.EMAIL_BASED.rawValue
    var profilePicUrl: [String] = []
    var userId: String? = nil
    var authCredential: AuthCredential? = nil
    var appleCredential: OAuthCredential? = nil
    var isEmailVerified: Bool = true
}

extension RegisterViewModel {
    func createUser(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.createNewUser(RegisterModel.create(vm: self), password: self.password ?? "") { (isSuccess, messageStr) in
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    func loginWithFacebook(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.loginWithFBAndGoogle(RegisterModel.create(vm: self), cred: self.authCredential!) { (isSuccess, messageStr) in
            _APP_MANAGER.setUserLogin(state: isSuccess)
            if isSuccess {
                _APP_MANAGER.setLoginType(LoginType.FACEBOOK.rawValue)
            }
            
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    func loginWithGoogle(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.loginWithFBAndGoogle(RegisterModel.create(vm: self), cred: self.authCredential!) { (isSuccess, messageStr) in
            _APP_MANAGER.setUserLogin(state: isSuccess)
            if isSuccess {
                _APP_MANAGER.setLoginType(LoginType.GOOGLE.rawValue)
            }
            
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    func loginWithApple(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.loginWithApple(RegisterModel.create(vm: self), cred: self.appleCredential!) { (isSuccess, messageStr) in
            _APP_MANAGER.setUserLogin(state: isSuccess)
            if isSuccess {
                _APP_MANAGER.setLoginType(LoginType.APPLE.rawValue)
            }
            
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    func getUserData(userId: String, completionHandler: @escaping completionHandlerWithResponseData) {
        _firebase.getUserData(userId: userId) { (isSuccess, data, message) in
            completionHandler(isSuccess, data, message)
        }
    }
}
