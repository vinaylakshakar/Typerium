//
//  SubscriptionVM.swift
//  Typerium
//
//  Created by Admin on 04/11/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class SubscriptionVM: NSObject {
    var receipt = ""
    var selectedSubscription: SubscriptionIdentifier = .none
    
    func saveInfo(block: @escaping blockCompletedWithStatus) {
        _firebase.updateSubscriptionInfo(subscriptionVM: self) { (isSuccess) in
            block(isSuccess)
        }
    }
}
