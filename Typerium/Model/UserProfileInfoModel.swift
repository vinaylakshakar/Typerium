//
//  UserProfileInfoModel.swift
//  HelpingHand
//
//  Created by Mohit Goyal on 10/04/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import UIKit
import SwiftyJSON

class UserProfileInfoModel: Codable {
    var id: String!
    var email: String?
    var profilePicUrl: [String] = []
    var loginType: String!
    var firstName: String?
    var lastName: String?
    var createdOn: Int64?
    var modifiedOn: Int64?
    var isBlocked: Bool = false
    var deviceId: String?
    var fcmToken: String?
    var userId: String?
    var createdBy: String = ""
    var modifiedBy: String = ""
    var subscriptionStatus: Bool = false
    var isEmailVerified: Bool = true
    var desc: String = ""
    var username: String = ""
    var receipt: String?
    var selectedSub: String?
    var subStartDate: Int64?
    var isDeactivated: Bool = false
    
    static let shared: UserProfileInfoModel = {
        if let instance = UserDefaults.standard.value(forKey: _DEFAULTS_USER_INFO) {
            let storedObject: Data = instance as! Data
            do {
                let decoder = JSONDecoder()
                let instance: UserProfileInfoModel = try decoder.decode(UserProfileInfoModel.self, from: storedObject)
                return instance
            } catch {
                print(error.localizedDescription)
                let instance = UserProfileInfoModel()
                return instance
            }
        }
        else {
            let instance = UserProfileInfoModel()
            return instance
        }
    }()
    
    func setProfileData(json: JSON, isSaveInPref: Bool = false) {
        if let id = json["id"].string {
            self.id = id
        }
        
        if let email = json["email"].string {
            self.email = email
        }
        
        if let profilePicUrl = json["profilePicUrl"].arrayObject as? [String] {
            self.profilePicUrl = profilePicUrl
        }
        
        if let loginType = json["loginType"].string {
            self.loginType = loginType
        }
        
        if let isBlocked = json["isBlocked"].bool {
            self.isBlocked = isBlocked
        }
        
        if let firstName = json["firstName"].string {
            self.firstName = firstName
        }
        
        if let lastName = json["lastName"].string {
            self.lastName = lastName
        }
        
        if let createdOn = json["createdOn"].int64 {
            self.createdOn = createdOn
        }
        
        if let modifiedOn = json["modifiedOn"].int64 {
            self.modifiedOn = modifiedOn
        }
        
        if let deviceId = json["deviceId"].string {
            self.deviceId = deviceId
        }
        
        if let fcmToken = json["fcmToken"].string {
            self.fcmToken = fcmToken
        }
        
        if let createdBy = json["createdBy"].string {
            self.createdBy = createdBy
        }
        
        if let modifiedBy = json["modifiedBy"].string {
            self.modifiedBy = modifiedBy
        }
        
        if let userId = json["userId"].string {
            self.userId = userId
        }
        
        if let subscriptionStatus = json["subscriptionStatus"].bool {
            self.subscriptionStatus = subscriptionStatus
        }
        
        if let isEmailVerified = json["isEmailVerified"].bool {
            self.isEmailVerified = isEmailVerified
        }
        
        if let desc = json["desc"].string {
            self.desc = desc
        }
        
        if let username = json["username"].string {
            self.username = username
        }
        
        self.receipt = nil
        if let receipt = json["receipt"].string {
            self.receipt = receipt
        }
        
        self.selectedSub = nil
        if let selectedSub = json["selectedSub"].string {
            self.selectedSub = selectedSub
        }
        
        self.subStartDate = nil
        if let subStartDate = json["subStartDate"].int64 {
            self.subStartDate = subStartDate
        }
        
        if let isDeactivated = json["isDeactivated"].bool {
            self.isDeactivated = isDeactivated
            
            if self.isDeactivated {
                UserInfoViewModel.deactivateAcc(status: false) { (isSuccess) in }
            }
        }
        
        if isSaveInPref {
            saveInPreference()
        }
    }
    
    func saveInPreference() {
        do {
            let jsonEncoder = JSONEncoder()
            UserDefaults.standard.set(try jsonEncoder.encode(_USER_INFO), forKey: _DEFAULTS_USER_INFO)
            UserDefaults.standard.synchronize()
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    func resetProfileData() {
        //Reset Cache data
        do {
            _USER_INFO = UserProfileInfoModel()
            
            let jsonEncoder = JSONEncoder()
            UserDefaults.standard.set(try jsonEncoder.encode(_USER_INFO), forKey: _DEFAULTS_USER_INFO)
            UserDefaults.standard.synchronize()
        }
        catch {
            print(error.localizedDescription)
        }
    }
}

extension UserProfileInfoModel {
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}
