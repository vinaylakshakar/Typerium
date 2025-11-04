//
//  EffectsVM.swift
//  Typerium
//
//  Created by Admin on 04/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

class EffectsVM: NSObject {
    var effectsData = EditEffectsModel(withDictionary: JSON())
    var pageNumber = 1
    var searchString = ""
    var pageSize = 20
    var isDataLoading : Bool = true
    
    
    func getEffectsAsset(loader: Bool,success : @escaping SuccessResponse) {
        var postData : JSONDictionary  = ["type" : "effects","is_category" : "false" ,"query" : "All","page" : pageNumber,"pagesize" : pageSize]
        
        if !searchString.isEmpty{
            postData["query"] = searchString
        }
        
        WebServices.postData(parameters: postData, endPoint: .images,loader: loader, success: {[weak self] (json) in
            guard let `self` = self else{return}
            let data = EditEffectsModel(withDictionary: json["data"])
            if self.pageNumber == 1{
                self.effectsData = data
                self.effectsData.imagesInfoArr.insert(ImageMode(with: JSON()), at: 0)
            }else{
                self.effectsData.imagesInfoArr.append(contentsOf: data.imagesInfoArr)
                self.effectsData.has_more = data.has_more
            }
            self.isDataLoading = false
            success(json)
        }) { (error) -> (Void) in
            self.isDataLoading = false
            _APP_ALERT.popAlert(message: error.localizedDescription, messageType: .error)
        }
    }
    
}
