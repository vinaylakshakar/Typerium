//
//  Firebase.swift
//  Moto Auksjon
//
//  Created by Mohit Goyal on 19/07/18.
//  Copyright © 2018 Mohit Goyal. All rights reserved.
//

import Foundation
import Firebase
import FirebaseAuth
import FirebaseStorage
import SwiftyJSON
import FirebaseDatabase

class Firebase {
    
    // MARK: Singleton Instance
    static let shared = Firebase()
    let ref: DatabaseReference! = Database.database().reference()
    
    var usersNodeRef: DatabaseReference {
        get {
            return ref.child(_FIREBASE_USERS_NODE)
        }
    }
    
    var layoutsNodeRef: DatabaseReference {
        get {
            return ref.child(_FIREBASE_LAYOUTS_NODE)
        }
    }
    
    var creationsNodeRef: DatabaseReference {
        get {
            return ref.child(_FIREBASE_CREATIONS)
        }
    }
    
    var supportReqNodeRef: DatabaseReference {
        get {
            return ref.child(_FIREBASE_SUPPORTREQ)
        }
    }
    
    class func setUpOfflineSupport() {
//        Database.database().isPersistenceEnabled = true
//        Database.database().reference(withPath: appDataNodeStr).keepSynced(true)
//        Database.database().reference(withPath: appUsersNodeStr).keepSynced(false)
//        Database.database().reference(withPath: appCategoryListNodeStr).keepSynced(true)
//        Database.database().reference(withPath: appBannerListNodeStr).keepSynced(true)
//        Database.database().reference(withPath: servicesListNodeStr).keepSynced(true)
    }
    
//    func getAppData() {
//        masterDataNodeRef.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                _APP_INFO.setAppData(json: json)
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//        }
//    }
    
    func handleLogin(_ loginModel: LoginModel, blockCompletedWith: @escaping blockCompletedWith) {
        Auth.auth().signIn(withEmail: loginModel.email, password: loginModel.password) { [weak self] authResult, error in
            guard let authResult = authResult else {
                blockCompletedWith(false, "ID_INVALID_PASSWORD".localized)
                return
            }
            
            let user = authResult.user
            guard user.isEmailVerified else {
                blockCompletedWith(false, "VERIFY_EMAIL_ADDRESS".localized)
                return
            }
            
            guard let ref = self else {
                blockCompletedWith(false, "ID_SERVER_ERROR_MSG".localized)
                return
            }

            ref.getUserData(loginModel, blockCompletedWith: blockCompletedWith)
        }
    }
    
    func getUserData(_ loginModel: LoginModel, blockCompletedWith: @escaping blockCompletedWith) {
        let query: DatabaseQuery = usersNodeRef.queryOrdered(byChild: "email").queryEqual(toValue: loginModel.email)
        query.observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                if let data = dict.values.first{
                    let json = JSON(data)
                    _USER_INFO.setProfileData(json: json, isSaveInPref: true)
                    blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
                }
            }
            else {
                blockCompletedWith(false, "LOGIN_FAILED".localized)
            }
        }) { (error) in
            print(error.localizedDescription)
            blockCompletedWith(false, "\(error.localizedDescription)")
        }
    }
    
    func checkUsernameAvl(str: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        usersNodeRef.queryOrdered(byChild: "username").queryEqual(toValue: str).observeSingleEvent(of: .value, with: { (snapshot) in
            if let _ = snapshot.value as? [String: AnyObject] {
                blockCompletedWithStatus(false)
            } else {
                blockCompletedWithStatus(true)
            }
        }) { (error) in
            blockCompletedWithStatus(false)
        }
    }
    
    func updateUserProfile(firstName: String, lastName: String, desc: String, username: String?, imageUrl: String?, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        if UserInfoViewModel.id.count > 0 {
            usersNodeRef.child(UserInfoViewModel.id).child("firstName").setValue(firstName)
            usersNodeRef.child(UserInfoViewModel.id).child("lastName").setValue(lastName)
            usersNodeRef.child(UserInfoViewModel.id).child("desc").setValue(desc)
            
            if username != nil {
                usersNodeRef.child(UserInfoViewModel.id).child("username").setValue(username!)
                _USER_INFO.username = username!
            }
            
            if imageUrl != nil {
                _USER_INFO.profilePicUrl.insert(imageUrl!, at: 0)
                usersNodeRef.child(UserInfoViewModel.id).child("profilePicUrl").setValue(_USER_INFO.profilePicUrl)
            }
            
            _USER_INFO.firstName = firstName
            _USER_INFO.lastName = lastName
            _USER_INFO.desc = desc
            _USER_INFO.saveInPreference()
            blockCompletedWithStatus(true)
        } else {
            _APP_MANAGER.logoutUser()
        }
    }
    
    func forgotPassword(email: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        Auth.auth().sendPasswordReset(withEmail: email) { error in
            if error == nil {
                blockCompletedWithStatus(true)
            } else {
                blockCompletedWithStatus(false)
            }
        }
    }
    
    func deactivateAcc(status: Bool, block: @escaping blockCompletedWithStatus) {
        if UserInfoViewModel.id.count > 0 {
            usersNodeRef.child(UserInfoViewModel.id).child("isDeactivated").setValue(status)
            block(true)
        } else {
            _APP_MANAGER.logoutUser()
        }
    }
    
    func changePassword(currentPass: String, newPass: String, blockCompletedWith: @escaping blockCompletedWith) {
        if let email = _USER_INFO.email {
            let user = Auth.auth().currentUser
            let credential = EmailAuthProvider.credential(withEmail: email, password: currentPass)

            user?.reauthenticate(with: credential, completion: {(authResult, error) in
                if error != nil {
                    blockCompletedWith(false, "\("ID_CURRENT_PASSWORD_INCORRECT".localized)")
                } else {
                    // User re-authenticated.
                    Auth.auth().currentUser?.updatePassword(to: newPass) { (error) in
                        if let error = error {
                            blockCompletedWith(false, "\(error.localizedDescription)")
                        }
                        else {
                            blockCompletedWith(true, "ID_PASSWORD_CHANGED_MESSAGE".localized)
                        }
                    }
                }
            })
        }
    }

    func createNewUser(_ registerModel: RegisterModel, password: String, blockCompletedWith: @escaping blockCompletedWith) {
        Auth.auth().createUser(withEmail: registerModel.email, password: password) { authResult, error in
            if error == nil {
                Auth.auth().currentUser?.sendEmailVerification(completion: { (errorInfo) in
                    if errorInfo == nil {
                        self.registerUserData(registerModel, blockCompletedWith: blockCompletedWith)
                    }
                    else {
                        blockCompletedWith(false, "\(errorInfo?.localizedDescription ?? "")")
                    }
                })
            }
            else {
                blockCompletedWith(false, "\(error?.localizedDescription ?? "")")
            }
        }
    }
    
    func loginWithFBAndGoogle(_ registerModel: RegisterModel, cred: AuthCredential, blockCompletedWith: @escaping blockCompletedWith) {
        Auth.auth().signIn(with: cred) { (authResult, error) in
            if error == nil {
                if registerModel.email.count > 0 {
                    self.registerUserData(registerModel, blockCompletedWith: blockCompletedWith)
                } else {
                    blockCompletedWith(true, "")
                }
            }
            else {
                blockCompletedWith(false, "\(error?.localizedDescription ?? "")")
            }
        }
    }
    
    func loginWithApple(_ registerModel: RegisterModel, cred: OAuthCredential, blockCompletedWith: @escaping blockCompletedWith) {
        Auth.auth().signIn(with: cred) { (authResult, error) in
            if error == nil {
                self.registerUserData(registerModel, blockCompletedWith: blockCompletedWith)
            }
            else {
                blockCompletedWith(false, "\(error?.localizedDescription ?? "")")
            }
        }
    }
    
    func registerUserData(_ registerModel: RegisterModel, blockCompletedWith: @escaping blockCompletedWith) {
        var query: DatabaseQuery!
        if registerModel.loginType == LoginType.APPLE.rawValue || registerModel.loginType == LoginType.FACEBOOK.rawValue {
            query = usersNodeRef.queryOrdered(byChild: "userId").queryEqual(toValue: registerModel.userId)
        }
        else {
            query = usersNodeRef.queryOrdered(byChild: "email").queryEqual(toValue: registerModel.email)
        }

        query.observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                if let data = dict.values.first {
                    let json = JSON(data)
                    _USER_INFO.setProfileData(json: json, isSaveInPref: true)

                    blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
                }
            }
            else {
                guard var userInfo = registerModel.createDic() else {
                    blockCompletedWith(false, "ID_REGISTRATION_FAILED".localized)
                    return
                }

                let newRef = self.usersNodeRef.childByAutoId()
                if let key = newRef.key {
                    userInfo["id"] = key
                    userInfo["createdBy"] = key
                    userInfo["modifiedBy"] = key
                    userInfo["createdOn"] = [".sv": "timestamp"]
                    userInfo["modifiedOn"] = [".sv": "timestamp"]

                    newRef.setValue(userInfo) { (error: Error?, ref:DatabaseReference) in
                        if let error = error {
                            print("Data could not be saved: \(error).")
                            blockCompletedWith(false, error.localizedDescription)
                        } else {
                            if registerModel.loginType == LoginType.GOOGLE.rawValue || registerModel.loginType == LoginType.APPLE.rawValue || registerModel.loginType == LoginType.FACEBOOK.rawValue {
                                let json = JSON(userInfo)
                                _USER_INFO.setProfileData(json: json, isSaveInPref: true)
                            }

                            blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
                        }
                    }
                }
            }
        }) { (error) in
            print(error.localizedDescription)
            blockCompletedWith(false, "\(error.localizedDescription)")
        }
    }
    
    func getUserData(userId: String, completionHandler: @escaping completionHandlerWithResponseData) {
        let query: DatabaseQuery! = usersNodeRef.queryOrdered(byChild: "userId").queryEqual(toValue: userId)
        query.observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                if let data = dict.values.first{
                    let json = JSON(data)
                    let userInfo = UserProfileInfoModel()
                    userInfo.setProfileData(json: json, isSaveInPref: false)
                    
                    completionHandler(true, userInfo, "ID_SUCCESS_MESSAGE".localized)
                }
            }
            else {
                completionHandler(false, nil, "".localized)
            }
        }) { (error) in
            print(error.localizedDescription)
            completionHandler(false, nil, "\(error.localizedDescription)")
        }
    }
    
    func updateSubscribedStatus(_ status: Bool, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        usersNodeRef.child(UserInfoViewModel.id).child("subscriptionStatus").setValue(status)
        _USER_INFO.subscriptionStatus = status
        _USER_INFO.saveInPreference()
        
        blockCompletedWithStatus(true)
    }

    func refreshUserData(_ email: String) {
        usersNodeRef.queryOrdered(byChild: "email").queryEqual(toValue: email).observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                if let data = dict.values.first{
                    let json = JSON(data)
                    _USER_INFO.setProfileData(json: json, isSaveInPref: true)
                }
            }
            else {
                _APP_MANAGER.logoutUser()
            }
        })
    }
    
    //MARK: Layout
    func getAllLayouts(completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
        layoutsNodeRef.observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                let json = JSON(dict)
                var layouts: [LayoutModel] = []
                for (_, json) in json {
                    guard let dic = json.dictionaryObject else {
                        continue
                    }
                    
                    if json["ia"].bool == true {
                        let layoutModel = LayoutModel(withDictionary: dic)
                        layouts.append(layoutModel)
                    }
                }
                
                completionHandlerWithResponseData(true, layouts, "ID_SUCCESS_MESSAGE".localized)
            }
            else {
                completionHandlerWithResponseData(true, [], "")
            }
        }) { (error) in
            print(error.localizedDescription)
            completionHandlerWithResponseData(false, nil, error.localizedDescription)
        }
    }
    
    //MARK: User Creations
    func savePhoto(creationModel: UserCreationsModel, id: String? = nil, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        guard var dic = creationModel.createDic() else {
            blockCompletedWithStatus(false)
            return
        }
        
        if id == nil {
            let newRef = creationsNodeRef.childByAutoId()
            guard let key = newRef.key else {
                blockCompletedWithStatus(false)
                return
            }
            
            dic["id"] = key
            dic["createdOn"] = [".sv": "timestamp"]
            dic["modifiedOn"] = [".sv": "timestamp"]
            newRef.setValue(dic)
        } else {
            dic["id"] = id!
            dic["modifiedOn"] = [".sv": "timestamp"]
            
            creationsNodeRef.child(id!).setValue(dic)
        }
        
        blockCompletedWithStatus(true)
    }
    
    func getCreations(forUserId userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
        creationsNodeRef.queryOrdered(byChild: "createdBy").queryEqual(toValue: userId).observeSingleEvent(of: .value, with: { (snapshot) in
            if let dict = snapshot.value as? [String: AnyObject] {
                let json = JSON(dict)
                var creations: [UserCreationsModel] = []
                for (_, json) in json {
                    guard let dic = json.dictionaryObject else {
                        continue
                    }
                    
                    if json["isArchived"].bool == false {
                        let creationModel = UserCreationsModel(withDictionary: dic)
                        creations.append(creationModel)
                    }
                }
                
                completionHandlerWithResponseData(true, creations, "ID_SUCCESS_MESSAGE".localized)
            }
            else {
                completionHandlerWithResponseData(true, [], "")
            }
        }) { (error) in
            print(error.localizedDescription)
            completionHandlerWithResponseData(false, nil, error.localizedDescription)
        }
    }
    
    func updateSubscriptionInfo(subscriptionVM: SubscriptionVM, block: @escaping blockCompletedWithStatus) {
        usersNodeRef.child(UserInfoViewModel.id).child("receipt").setValue(subscriptionVM.receipt)
        usersNodeRef.child(UserInfoViewModel.id).child("selectedSub").setValue(subscriptionVM.selectedSubscription.rawValue)
        usersNodeRef.child(UserInfoViewModel.id).child("subStartDate").setValue([".sv": "timestamp"])
        
        _USER_INFO.receipt = subscriptionVM.receipt
        _USER_INFO.selectedSub = subscriptionVM.selectedSubscription.rawValue
        _USER_INFO.saveInPreference()
        block(true)
        
    }
    
    //MARK: Help Center
    func saveHelpInfo(_ contactInfoM: ContactUsModel, block: @escaping blockCompletedWithStatus) {
        guard var dic = contactInfoM.createDic() else {
            block(false)
            return
        }
        
        let newRef = supportReqNodeRef.childByAutoId()
        guard let key = newRef.key else {
            block(false)
            return
        }
        
        dic["id"] = key
        dic["createdOn"] = [".sv": "timestamp"]
        dic["modifiedOn"] = [".sv": "timestamp"]
        newRef.setValue(dic)
        
        block(true)
    }
    
//    func updateProfile() {
//        usersNodeRef.child("//TODO: userID").setValue("//TODO: User Info Dictionary")
//    }
//
//    func getUserInfoForUserId(_ userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appUsersNodeStr).queryOrdered(byChild: "id").queryEqual(toValue: userId).observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                let dic = json[userId]
//                let userInfo = UserProfileInfoModel()
//                userInfo.setObjInfo(json: dic)
//                completionHandlerWithResponseData(true, userInfo, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                _APP_MANAGER.logoutUser()
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        })
//    }
//
//    func updateUserProfilePic(arr: [String], blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        ref.child(Firebase.appUsersNodeStr).child(UserInfoViewModel.id).child("profilePicUrl").setValue(arr)
//        blockCompletedWithStatus(true)
//    }
//
//    func updateUserHoliday(arr: [Int64], blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        ref.child(Firebase.appUsersNodeStr).child(UserInfoViewModel.id).child("holidayDates").setValue(arr)
//        blockCompletedWithStatus(true)
//    }
//
//    func updateUserProfileInfo(name: String, countryCode: String, mobileNum: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        let nodeRef = ref.child(Firebase.appUsersNodeStr).child(UserInfoViewModel.id)
//        nodeRef.child("name").setValue(name)
//        nodeRef.child("countryCode").setValue(countryCode)
//        nodeRef.child("mobileNumber").setValue(mobileNum)
//        blockCompletedWithStatus(true)
//    }
//
//    func updateUserAddresses(arr: [AddressModel], blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        var addressArr: [[String: Any]] = []
//        for address in arr {
//            addressArr.append(address.createDic()!)
//        }
//
//        ref.child(Firebase.appUsersNodeStr).child(UserInfoViewModel.id).child("addresses").setValue(addressArr)
//        blockCompletedWithStatus(true)
//    }
//
//    func getProfilePicArrFor(userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appUsersNodeStr).child(userId).child("profilePicUrl").observeSingleEvent(of: .value, with: { (snapshot) in
//            if let urls = snapshot.value as? [String] {
//                completionHandlerWithResponseData(true, urls, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func getMobileNumberFor(userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appUsersNodeStr).child(userId).child("mobileNumber").observeSingleEvent(of: .value, with: { (snapshot) in
//            if let mobileNum = snapshot.value as? String {
//                completionHandlerWithResponseData(true, mobileNum, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func updateMobileNum(_ mobileNum: String) {
//        let query = ref.child(Firebase.appUsersNodeStr)
//        query.child(UserInfoViewModel.id).child("mobileNumber").setValue(mobileNum)
//    }
//
//    func updateAvailability(availabilityList: AvailabilityTimeListViewModel, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        _USER_INFO.availabilityData = availabilityList.availabilityList
//        _USER_INFO.saveInPreference()
//
//        var dataDic: [String: Any] = [:]
//        for (key, value) in availabilityList.availabilityList {
//            dataDic[key] = value.createDic()
//        }
//
//        let nodeRef = ref.child(Firebase.appUsersNodeStr).child(UserInfoViewModel.id)
//        nodeRef.child("availabilityData").setValue(dataDic)
//        blockCompletedWithStatus(true)
//    }
//
//    func updateRatingOnUser(serviceProviderId: String, rating: Int, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        let prntRef = ref.child(Firebase.appUsersNodeStr).child(serviceProviderId)
//
//        prntRef.runTransactionBlock({ (result: MutableData) -> TransactionResult in
//            if var objInfo = result.value as? [String: Any] {
//                if let ratingCount = objInfo["totalStarRating"] as? Int {
//                    objInfo["totalStarRating"] = (ratingCount + rating) as AnyObject?
//                }
//                else {
//                    objInfo["totalStarRating"] = rating as AnyObject?
//                }
//
//                if let bookingCount = objInfo["totalRatedBookings"] as? Int {
//                    objInfo["totalRatedBookings"] = (bookingCount + 1) as AnyObject?
//                }
//                else {
//                    objInfo["totalRatedBookings"] = 1 as AnyObject?
//                }
//
//                // Set value and report transaction success
//                result.value = objInfo
//
//                blockCompletedWithStatus(true)
//                return TransactionResult.success(withValue: result)
//            }else{
//                return TransactionResult.success(withValue: result)
//            }
//        }) { (error,completion,snap) in
//            //Nothing
//        }
//    }
//
//    func updateToken(tokenStr: String) {
//        let query = ref.child(Firebase.appUsersNodeStr)
//        query.child(UserInfoViewModel.id).child("fcmToken").setValue(tokenStr)
//    }
//
//    func getFcmTokenFor(userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appUsersNodeStr).child(userId).child("fcmToken").observeSingleEvent(of: .value, with: { (snapshot) in
//            if let fcmToken = snapshot.value as? String {
//                completionHandlerWithResponseData(true, fcmToken, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    //MARK:
//    //MARK: App Banner
//    func getAllBanners(completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appBannerListNodeStr).queryOrdered(byChild: "isActive").queryEqual(toValue: true).observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var banners: [BannerModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let bannerModel = BannerModel(withDictionary: dic)
//                    banners.append(bannerModel)
//                }
//
//                completionHandlerWithResponseData(true, banners, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    //MARK:
//    //MARK: Category Ops
//    func getAllCategories(completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.appCategoryListNodeStr).queryOrdered(byChild: "isActive").queryEqual(toValue: true).observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var categories: [CategoryModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let categoryModel = CategoryModel(withDictionary: dic)
//                    categories.append(categoryModel)
//                }
//
//                completionHandlerWithResponseData(true, categories, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    //MARK:
//    //MARK: Services Info
//    func getServiceInfoFor(serviceId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        let query = ref.child(Firebase.servicesListNodeStr)
//        query.child(serviceId).observeSingleEvent(of: .value) { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                var serviceInfo: ServiceInfoModel?
//                let serviceInfoModel = ServiceInfoModel(withDictionary: dict)
//                serviceInfo = serviceInfoModel
//
//                completionHandlerWithResponseData(true, serviceInfo, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, nil, "")
//            }
//        }
//    }
//
//    func getServiceListForCategory(_ catStr: String?, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        var query: DatabaseQuery!
//        if let searchStr = catStr {
//            query = ref.child(Firebase.servicesListNodeStr).queryOrdered(byChild: "categoryTitle").queryEqual(toValue: searchStr)
//        } else {
//            query = ref.child(Firebase.servicesListNodeStr)
//        }
//
//        query.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var serviceInfoArr: [ServiceInfoModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let serviceInfoModel = ServiceInfoModel(withDictionary: dic)
//                    serviceInfoArr.append(serviceInfoModel)
//                }
//
//                completionHandlerWithResponseData(true, serviceInfoArr, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func getServiceListForUser(_ id: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.servicesListNodeStr).queryOrdered(byChild: "userId").queryEqual(toValue: id).observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var serviceInfoArr: [ServiceInfoModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let serviceInfoModel = ServiceInfoModel(withDictionary: dic)
//                    serviceInfoArr.append(serviceInfoModel)
//                }
//
//                completionHandlerWithResponseData(true, serviceInfoArr, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
    
//    //MARK:
//    //MARK: Chat
//    func getChatHead(withUniqueId uniqueId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        ref.child(Firebase.chatHeadNodeStr).queryOrdered(byChild: "uniqueId").queryEqual(toValue: uniqueId).observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                var chatHead: ChatHeadModel!
//                let json = JSON(dict)
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    chatHead = ChatHeadModel(withDictionary: dic)
//                    break
//                }
//
//                completionHandlerWithResponseData(true, chatHead, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func createChatHead(_ chatHeadModel: ChatHeadModel, blockCompletedWith: @escaping blockCompletedWith) {
//        let newDic = chatHeadModel.createDic()
//        ref.child(Firebase.chatHeadNodeStr).child(chatHeadModel.id).setValue(newDic)
//        blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//    }
//
//    func getAllChatHeads(forUserId userId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        var query: DatabaseQuery!
//        if _APP_MANAGER.isAppInClientMode {
//            query = ref.child(Firebase.chatHeadNodeStr).queryOrdered(byChild: "userId").queryEqual(toValue: userId)
//        } else {
//            query = ref.child(Firebase.chatHeadNodeStr).queryOrdered(byChild: "serviceProviderId").queryEqual(toValue: userId)
//        }
//
//        query.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var chatHeads: [ChatHeadModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let chatHeadModel = ChatHeadModel(withDictionary: dic)
//                    chatHeads.append(chatHeadModel)
//                }
//
//                completionHandlerWithResponseData(true, chatHeads, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func addChatMessage(_ messageModel: MessageModel, uniqueId: String, chatHeadId: String, blockCompletedWith: @escaping blockCompletedWith) {
//        let newRef = ref.child(Firebase.chatNodeStr).child(uniqueId).childByAutoId()
//        if let key = newRef.key {
//            var newMessageDic = messageModel.createDic()
//            newMessageDic!["id"] = key
//            newRef.setValue(newMessageDic)
//
//            ref.child(Firebase.chatHeadNodeStr).child(chatHeadId).child("lastMsg").setValue(messageModel.message)
//            ref.child(Firebase.chatHeadNodeStr).child(chatHeadId).child("lastMsgTime").setValue(messageModel.time)
//
//            blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//        }
//    }
//
//    func getChatMessages(uniqueId: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        let query = ref.child(Firebase.chatNodeStr).child(uniqueId)//.queryLimited(toLast: 20)
//
//        query.observe(.childAdded, with: { snapshot in
//            if  let dict = snapshot.value as? [String: Any] {
//                let messageModel = MessageModel(withDictionary: dict)
//                completionHandlerWithResponseData(true, messageModel, "ID_SUCCESS_MESSAGE".localized)
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func removeChatHeadObserver(uniqueId: String) {
//        ref.child(Firebase.chatNodeStr).child(uniqueId).removeAllObservers()
//    }
//
//    //MARK:
//    //MARK: Book Services
//    func bookNewService(_ bookServiceModel: BookServiceModel, blockCompletedWith: @escaping blockCompletedWith) {
//        let newDic = bookServiceModel.createDic()
//        ref.child(Firebase.bookedServicesNodeStr).child(bookServiceModel.id).setValue(newDic)
//        self.sendNewBookingPushNotification(bookServiceModel: bookServiceModel)
//        blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//    }
//
//    func sendNewBookingPushNotification(bookServiceModel: BookServiceModel) {
//        _firebase.getFcmTokenFor(userId: bookServiceModel.serviceProviderId) { (isSuccess, fcmToken, messageStr) in
//            if isSuccess {
//                guard let token = fcmToken as? String else {
//                    return
//                }
//
//                let dataDic: [String: String] = ["notificationType": "\(NotificationType.VIEW_BOOKING.rawValue)", "bookingId": bookServiceModel.id, "serviceId": bookServiceModel.serviceId, "notificationUserType": "\(NotificationUserType.SERVICE_PROVIDER.rawValue)"]
//
//                let body = bookServiceModel.serviceType == ServiceBookingType.BOOKVIST.rawValue ? String(format: "ID_NEW_VISIT_BOOKING_MESSAGE".localized, bookServiceModel.userName) :  String(format: "ID_NEW_HIRE_BOOKING_MESSAGE".localized, bookServiceModel.userName)
//
//                let sender = PushNotificationSender()
//                sender.sendPushNotification(to: token, title: "ID_NEW_BOOKING_TITLE".localized, body: body, dataDic: dataDic)
//            }
//        }
//    }
//
//    func getAllBookingsForLoggedInUser(completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        var query: DatabaseQuery!
//        if _APP_MANAGER.isAppInClientMode {
//            query = ref.child(Firebase.bookedServicesNodeStr).queryOrdered(byChild: "userId").queryEqual(toValue: UserInfoViewModel.id)
//        } else {
//            query = ref.child(Firebase.bookedServicesNodeStr).queryOrdered(byChild: "serviceProviderId").queryEqual(toValue: UserInfoViewModel.id)
//        }
//
//        query.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var services: [BookServiceModel] = []
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    let bookedServiceModel = BookServiceModel(withDictionary: dic)
//                    services.append(bookedServiceModel)
//                }
//
//                completionHandlerWithResponseData(true, services, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(true, [], "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func getBookingInfoForId(id: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        let query: DatabaseQuery! = ref.child(Firebase.bookedServicesNodeStr).queryOrdered(byChild: "id").queryEqual(toValue: id)
//
//        query.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var serviceInfo: BookServiceModel!
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    serviceInfo = BookServiceModel(withDictionary: dic)
//                    break
//                }
//                completionHandlerWithResponseData(true, serviceInfo, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    func updateBookingStatus(withBookingId bookingId: String, status: Int, amount: Int? = nil, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        ref.child(Firebase.bookedServicesNodeStr).child(bookingId).child("status").setValue(status)
//
//        if let finalAmount = amount {
//            ref.child(Firebase.bookedServicesNodeStr).child(bookingId).child("amountPaid").setValue(finalAmount)
//        }
//
//        blockCompletedWithStatus(true)
//    }
//
//    func updateRating(withBookingId bookingId: String, val: Int, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
//        ref.child(Firebase.bookedServicesNodeStr).child(bookingId).child("ratingVal").setValue(val)
//        blockCompletedWithStatus(true)
//    }
//
//    func addRating(_ ratingModel: RatingModel, blockCompletedWith: @escaping blockCompletedWith) {
//        let newDic = ratingModel.createDic()
//        ref.child(Firebase.ratingListNodeStr).child(ratingModel.id).setValue(newDic)
//        blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//    }
//
//    func getRatingInfo(forBookingId id: String, completionHandlerWithResponseData: @escaping completionHandlerWithResponseData) {
//        let query: DatabaseQuery! = ref.child(Firebase.ratingListNodeStr).queryOrdered(byChild: "bookingId").queryEqual(toValue: id)
//
//        query.observeSingleEvent(of: .value, with: { (snapshot) in
//            if let dict = snapshot.value as? [String: AnyObject] {
//                let json = JSON(dict)
//                var ratingInfo: RatingModel!
//                for (_, json) in json {
//                    guard let dic = json.dictionaryObject else {
//                        continue
//                    }
//
//                    ratingInfo = RatingModel(withDictionary: dic)
//                    break
//                }
//
//                completionHandlerWithResponseData(true, ratingInfo, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                completionHandlerWithResponseData(false, nil, "")
//            }
//        }) { (error) in
//            print(error.localizedDescription)
//            completionHandlerWithResponseData(false, nil, error.localizedDescription)
//        }
//    }
//
//    //MARK:
//    //MARK: Become Service Provider
//    func raiseServiceProviderRequest(_ becomeServiceProviderModel: BecomeServiceProviderModel, blockCompletedWith: @escaping blockCompletedWith) {
//        let newDic = becomeServiceProviderModel.createDic()
//        ref.child(Firebase.becomeServiceProviderListNodeStr).child(becomeServiceProviderModel.id).setValue(newDic)
//        blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//    }
//
//    func checkServiceProviderRequest(_ userId: String, blockCompletedWith: @escaping blockCompletedWith) {
//        ref.child(Firebase.becomeServiceProviderListNodeStr).queryOrdered(byChild: "userId").queryEqual(toValue: userId).observeSingleEvent(of: .value, with: { (snapshot) in
//            if (snapshot.value as? [String: AnyObject]) != nil {
//                blockCompletedWith(true, "ID_SUCCESS_MESSAGE".localized)
//            }
//            else {
//                blockCompletedWith(false, "")
//            }
//        }) { (error) in
//            blockCompletedWith(false, error.localizedDescription)
//        }
//    }
    
    //MARK: Generic
    func uploadToFirebaseStorage(data: Data, path: String, contentType: String, blockCompletedWith: @escaping blockCompletedWith) {
        let metadata = StorageMetadata()
        if contentType.count > 0 {
            metadata.contentType = contentType
        }

        let store = Storage.storage()
        let storeRef = store.reference().child(path)
        let _ = storeRef.putData(data, metadata: metadata) { (metadata, error) in
            guard let _ = metadata else {
                print("error occured: \(error.debugDescription)")
                blockCompletedWith(false, "")
                return
            }

            storeRef.downloadURL(completion: { (url, error) in
                if let urlText = url?.absoluteString {
                    blockCompletedWith(true, urlText)
                }
                else {
                    blockCompletedWith(false, "")
                }
            })
        }
    }
}
