//
//  ContactUsViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 18/11/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct ContactUsViewModel {
    var subject: String = ""
    var message: String = ""
}

extension ContactUsViewModel {
    func saveInfo(block: @escaping blockCompletedWithStatus) {
        _firebase.saveHelpInfo(ContactUsModel.create(vm: self)) { (isSuccess) in
            block(isSuccess)
        }
    }
}
