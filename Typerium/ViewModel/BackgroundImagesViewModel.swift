//
//  BackgroundImagesViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 17/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

class BackgroundImagesViewModel {
    var backgrounData = BackgroundImagesModel(withDictionary: JSON())
    var backgroundPageNumber = 1
    var backgroundQueryId = CategoryModel(key: "0", value: "All")
    var backgroundPageSize = "20"
    var backgroundIsCategory = true
    
    var searchString = ""
    
    var requestType : HomeAssetRquestType = .Background
    var isDataLoading : Bool = true
    
    func getHomeAsset(loader: Bool,success : @escaping SuccessResponse) {
        
        var postData : JSONDictionary  = ["type" : requestType.rawValue,"is_category" : backgroundIsCategory ? "true" : "false" ,"query" : backgroundQueryId.key == "0" ? "All" : backgroundQueryId.key,"page" : backgroundPageNumber,"pagesize" : backgroundPageSize]
        
        if !backgroundIsCategory  {
           postData["query"] = searchString
        }
        
        WebServices.postData(parameters: postData, endPoint: .images,loader: loader, success: {[weak self] (json) in
            guard let `self` = self else{return}
            let data = BackgroundImagesModel(withDictionary: json["data"])
            if self.backgroundPageNumber == 1{
                self.backgrounData = data
            }else{
                self.backgrounData.imagesInfoArr.append(contentsOf: data.imagesInfoArr)
                self.backgrounData.has_more = data.has_more
            }
            self.isDataLoading = false
            success(json)
        }) { (error) -> (Void) in
            self.isDataLoading = false
            _APP_ALERT.popAlert(message: error.localizedDescription, messageType: .error)
        }
    }
}

extension BackgroundImagesViewModel {
    func getBgImages(isCat: Bool, query: String) {
        
    }
}

extension BackgroundImagesViewModel {
    var numberOfImages: Int {
        return backgrounData.imagesInfoArr.count
    }
    
    func itemAtIndex(_ index: Int) -> ImageMode {
        return backgrounData.imagesInfoArr[index]
    }
}
