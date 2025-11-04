//
//  UserCreationsModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 22/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct UserCreationsModel: Codable {
    var id: String?
    var layoutId: String?
    var ds: String? //Display name of layout
    let h: Int
    let w: Int
    var imgUrl: String?
    var platform: String = _PLATFORM
    var createdBy: String = UserInfoViewModel.id
    var modifiedBy: String = UserInfoViewModel.id
    var createdOn: Int64? = nil
    var modifiedOn: Int64? = nil
    var deviceId: String = _DEVICE_ID
    var isArchived: Bool = false
    
    var editInfo: EditInfoModel!
}

extension UserCreationsModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        imgUrl = dictionary["imgUrl"] as? String
        w = dictionary["w"] as? Int ?? 0
        h = dictionary["h"] as? Int ?? 0
        ds = dictionary["ds"] as? String
        layoutId = dictionary["layoutId"] as? String
        id = dictionary["id"] as? String
        isArchived = dictionary["isArchived"] as? Bool ?? false
        
        if let editInfo = dictionary["editInfo"] as? [String: Any] {
            self.editInfo = EditInfoModel(withDictionary: editInfo)
        }
    }
    
    static func create(vm: LayoutInfoViewModel, editVM: EditVM, finalImageUrl: String, originalImageUrl: String?) -> UserCreationsModel {
        guard let profileImagesModel = UserCreationsModel(vm, editVM: editVM, finalImageUrl: finalImageUrl, originalImageUrl: originalImageUrl) else {
            fatalError("Error in creating UserCreationsModel")
        }
        
        return profileImagesModel
    }
}

extension UserCreationsModel {
    init?(_ vm: LayoutInfoViewModel, editVM: EditVM, finalImageUrl: String, originalImageUrl: String?) {
        self.layoutId = vm.id ?? ""
        self.ds = vm.displayName
        self.h = vm.heigh
        self.w = vm.width
        self.imgUrl = finalImageUrl
        self.editInfo = EditInfoModel.create(vm: editVM, bgImage: originalImageUrl)
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func saveModelInPreference() {
        do {
            let jsonEncoder = JSONEncoder()
            UserDefaults.standard.set(try jsonEncoder.encode(self), forKey: _CREATION_MODEL_INFO)
            UserDefaults.standard.synchronize()
        }
        catch {
            print(error.localizedDescription)
        }
    }
    
    static func retriveModelFromPref() -> UserCreationsModel?{
        if let instance = UserDefaults.standard.value(forKey: _CREATION_MODEL_INFO) {
            let storedObject: Data = instance as! Data
            do {
                let decoder = JSONDecoder()
                let instance: UserCreationsModel = try decoder.decode(UserCreationsModel.self, from: storedObject)
                return instance
            } catch {
                return nil
            }
        }
        return nil
    }
}
