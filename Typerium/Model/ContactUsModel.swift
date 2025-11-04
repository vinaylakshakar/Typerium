//
//  ContactUsModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 18/11/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct ContactUsModel: Codable {
    var id: String = ""
    var subject: String = ""
    var message: String = ""
    var platform: String = _PLATFORM
    var createdBy: String = UserInfoViewModel.id
    var modifiedBy: String = UserInfoViewModel.id
    var createdOn: Int64? = nil
    var modifiedOn: Int64? = nil
    var deviceId: String = _DEVICE_ID
}

extension ContactUsModel {
    static func create(vm: ContactUsViewModel) -> ContactUsModel {
        guard let contactModel = ContactUsModel(vm) else {
            fatalError("Error in creating ContactUsModel")
        }
        
        return contactModel
    }
}

extension ContactUsModel {
    init?(_ vm: ContactUsViewModel) {
        self.subject = vm.subject
        self.message = vm.message
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}
