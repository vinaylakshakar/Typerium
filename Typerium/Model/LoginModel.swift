//
//  LoginModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 27/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct LoginModel: Encodable {
    let email: String
    let password: String
}

extension LoginModel {
    static func create(vm: LoginViewModel) -> LoginModel {
        guard let loginModel = LoginModel(vm) else {
            fatalError("Error in creating LoginModel")
        }
        
        return loginModel
    }
}

extension LoginModel {
    init?(_ vm: LoginViewModel) {
        self.email = vm.email
        self.password = vm.password
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}
