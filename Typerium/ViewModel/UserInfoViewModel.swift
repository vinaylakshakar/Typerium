//
//  UserInfoViewModel.swift
//  HelpingHand
//
//  Created by Mohit Goyal on 29/09/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import Foundation

struct UserInfoViewModel {
    static var id: String { return _USER_INFO.id}
    static var firstName: String { return _USER_INFO.firstName ?? "" }
    static var lastName: String { return _USER_INFO.lastName ?? "" }
    static var email: String { return _USER_INFO.email ?? "" }
    static var profilePicUrl: String? { return _USER_INFO.profilePicUrl.count > 0 ? _USER_INFO.profilePicUrl[0] : nil }
    static var isBlocked: Bool { return _USER_INFO.isBlocked }
    static var fcmToken: String? { return _USER_INFO.fcmToken }
    static var loginType: String { return _USER_INFO.loginType }
    static var userId: String? { return _USER_INFO.userId }
    static var subscriptionStatus: Bool { return _USER_INFO.subscriptionStatus }
    static var desc: String { return _USER_INFO.desc }
    static var username: String { return _USER_INFO.username }
    static var receipt: String? { return _USER_INFO.receipt }
    static var selectedSubscription: SubscriptionIdentifier { return SubscriptionIdentifier(rawValue: _USER_INFO.selectedSub ?? "none") ?? .none}
    static var subscriptionStartDate: Int64? { return _USER_INFO.subStartDate }
}

extension UserInfoViewModel {
    static func changePassword(currentPass: String, newPass: String, blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.changePassword(currentPass: currentPass, newPass: newPass) { (isSuccess, messageStr) in
            blockCompletedWith(isSuccess, messageStr)
        }
    }
    
    static func deactivateAcc(status: Bool, block: @escaping blockCompletedWithStatus) {
        _firebase.deactivateAcc(status: status) { (isSuccess) in
            block(isSuccess)
        }
    }
}
