//
//  AppSetUp.swift
//  LookrStylist
//
//  Created by Mohit Goyal on 05/06/18.
//  Copyright © 2018 Mohit Goyal. All rights reserved.
//

import Foundation
import AppleGenericKeychain

class AppSetup {
    
    //MARK:
    //MARK: Initialize App on Start
    class func initializeApp() {
        self.setUniqueDeviceKey()
        
        self.setLoginState()
    }
    
    //MARK:
    //MARK: Generate or Fetch the unique id for device
    class func setUniqueDeviceKey() {
        do {
            let passwordItem = KeychainPasswordItem(service: KeychainConfiguration.serviceName, account: _KEYCHAIN_DEVICE_UNIQUE_ID, accessGroup: KeychainConfiguration.accessGroup)
            
            let key = try passwordItem.readPassword()
            _APP_MANAGER.deviceUniqueKey = key
        }
        catch KeychainPasswordItem.KeychainError.noPassword {
            print("KeychainError.noPassword")
            if let keyStr =  UserDefaults.standard.object(forKey: _KEYCHAIN_DEVICE_UNIQUE_ID) as? String {
                _APP_MANAGER.deviceUniqueKey = keyStr
            }
            else {
                generateAndStoreUniqueID()
            }
        }
        catch {
            print("Error reading password from keychain - \(error)")
        }
    }
    
    class func generateAndStoreUniqueID() {
        let uuid = UUID().uuidString
        
        do {
            // This is a new account, create a new keychain item with the account name.
            let passwordItem = KeychainPasswordItem(service: KeychainConfiguration.serviceName, account: _KEYCHAIN_DEVICE_UNIQUE_ID, accessGroup: KeychainConfiguration.accessGroup)
            
            // Save the password for the new item.
            try passwordItem.savePassword(uuid)
            
            _APP_MANAGER.deviceUniqueKey = uuid;
        }
        catch {
            print("Error updating keychain - \(error)")
            
            UserDefaults.standard.set(uuid, forKey: _KEYCHAIN_DEVICE_UNIQUE_ID)
            UserDefaults.standard.synchronize()
            
            _APP_MANAGER.deviceUniqueKey = uuid;
        }
    }
    
    //MARK:
    //MARK: Set user login state (isUserLoggedIn?)
    class func setLoginState() -> Void {
        if UserDefaults.standard.object(forKey: _isUserLoggedIn) == nil {
            UserDefaults.standard.set(false, forKey: _isUserLoggedIn)
            UserDefaults.standard.synchronize()
        }
        else {
            if _APP_MANAGER.isUserLoggedIn {
                //Nothing now
            }
        }
    }
}
