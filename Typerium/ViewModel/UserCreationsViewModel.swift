//
//  UserCreationsViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 22/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class UserCreationsViewModel {
    var creations: [UserCreationsModel] = []
}

extension UserCreationsViewModel {
    static func saveImage(image: UIImage, editVM: EditVM, layoutInfo: LayoutInfoViewModel, block: @escaping blockCompletedWithStatus) {
        self.uploadImage(image: image) { (isSuccess, finalOutputUrl) in
            guard isSuccess else {
                block(false)
                return
            }
            
            if !editVM.isBackgroundSetToColor {
                if editVM.id == nil || (editVM.id != nil && editVM.isBackgroundImageUpdated) {
                    self.uploadImage(image: editVM.backgroundImage) { (isSuccess, originalImgUrl) in
                        guard isSuccess else {
                            block(false)
                            return
                        }
                        
                        self.saveCreation(finalOutputUrl, originalImgUrl: originalImgUrl, editVM: editVM, layoutInfo: layoutInfo, block: block)
                    }
                } else {
                    self.saveCreation(finalOutputUrl, editVM: editVM, layoutInfo: layoutInfo, block: block)
                }
            } else {
                self.saveCreation(finalOutputUrl, editVM: editVM, layoutInfo: layoutInfo, block: block)
            }
        }
    }
    
    static func saveCreation(_ finalOutputUrl: String, originalImgUrl: String? = nil, editVM: EditVM, layoutInfo: LayoutInfoViewModel, block: @escaping blockCompletedWithStatus) {
        _firebase.savePhoto(creationModel: UserCreationsModel.create(vm: layoutInfo, editVM: editVM, finalImageUrl: finalOutputUrl, originalImageUrl: originalImgUrl), id: editVM.id) { (isSaved) in
            block(isSaved)
        }
    }
    
    static func uploadImage(image: UIImage, block: @escaping blockCompletedWith) {
        guard let imageData = image.jpegData(compressionQuality: 1.0) else {
            block(false, "")
            return
        }
        
        let fileName = "Img-\(Date().toMillis() ?? 1111).jpg"
        let path = "userCreations/\(UserInfoViewModel.id)/\(fileName)"
        _firebase.uploadToFirebaseStorage(data: imageData, path: path, contentType: "image/jpeg") { (isSuccess, urlStr) in
            if isSuccess {
                block(true, urlStr)
            } else {
                block(false, "")
            }
        }
    }
    
    func getCreations(blockCompletedWith: @escaping blockCompletedWith) {
        _firebase.getCreations(forUserId: UserInfoViewModel.id) { (isSuccess, data, message) in
            guard let creationsArr = data as? [UserCreationsModel] else {
                blockCompletedWith(isSuccess, message)
                return
            }
            
            self.creations = creationsArr
            blockCompletedWith(isSuccess, message)
        }
    }
}

extension UserCreationsViewModel {
    var numberOfItems: Int {
        return self.creations.count
    }
    
    func itemAtIndex(_ index: Int) -> CreationInfoViewModel {
        return CreationInfoViewModel(creationInfo: self.creations[index])
    }
}

struct CreationInfoViewModel {
    let creationInfo: UserCreationsModel!
}

extension CreationInfoViewModel {
    var imgUrl: String? {
        return creationInfo.imgUrl
    }
    
    var editInfo: EditInfoModel {
        return creationInfo.editInfo
    }
    
    var layoutId: String? {
        return creationInfo.layoutId
    }
    
    var id: String {
        return creationInfo.id!
    }
}
