//
//  LoginViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 27/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct LoginViewModel {
    let email: String
    let password: String
}

extension LoginViewModel {
    func tryLogin(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.handleLogin(LoginModel.create(vm: self)) { (isSuccess, messageStr) in
            _APP_MANAGER.setUserLogin(state: isSuccess)
            if isSuccess {
                _APP_MANAGER.setLoginType(LoginType.EMAIL_BASED.rawValue)
            }
            
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    static func forgotPassword(email: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        _firebase.forgotPassword(email: email) { (isSuccess) in
            blockCompletedWithStatus(isSuccess)
        }
    }
}
