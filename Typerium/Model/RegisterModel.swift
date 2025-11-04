//
//  RegisterModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 27/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct RegisterModel: Codable {
    var id: String = ""
    var firstName: String = ""
    var lastName: String = ""
    let email: String
    let loginType: String
    var isBlocked: Bool = false
    var platform: String = _PLATFORM
    var createdBy: String = ""
    var modifiedBy: String = ""
    var createdOn: Int64? = nil
    var modifiedOn: Int64? = nil
    var deviceId: String = _DEVICE_ID
    var profilePicUrl: [String] = []
    var userId: String? = nil
    var fcmToken: String = ""
    var subscriptionStatus: Bool = false
    var isEmailVerified: Bool!
    var isDeactivated: Bool = false
}

extension RegisterModel {
    static func create(vm: RegisterViewModel) -> RegisterModel {
        guard let registerModel = RegisterModel(vm) else {
            fatalError("Error in creating RegisterModel")
        }
        
        return registerModel
    }
}

extension RegisterModel {
    init?(_ vm: RegisterViewModel) {
        self.firstName = vm.firstName ?? ""
        self.lastName = vm.lastName ?? ""
        self.email = vm.email ?? ""
        self.loginType = vm.loginType
        self.profilePicUrl = vm.profilePicUrl
        self.userId = vm.userId
        self.isEmailVerified = vm.isEmailVerified
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}
