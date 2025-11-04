//
//  StockImagesViewModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 17/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

enum HomeAssetRquestType : String {
    case Background = "background"
    case Stock = "stock"
}
class StockImagesViewModel {
    var stokPageNumber = 1
    var stokQueryId = CategoryModel(key: "2", value: "Adventure")
    var stokePageSize = "20"
    var stockIsCategory = true
    var stockData = StockModel(withDictionary: JSON())
    var searchString = ""
    var requestType : HomeAssetRquestType = .Stock
    var isDataLoading : Bool = true
    
    func getHomeAsset(loader: Bool,success : @escaping SuccessResponse) {
        var postData : JSONDictionary = [:]
        
        postData = ["type" : requestType.rawValue,"is_category" : stockIsCategory ? "true" : "false","query" : stokQueryId.key,"page" : stokPageNumber,"pagesize" : stokePageSize]
        
        if !stockIsCategory  {
           postData["query"] = searchString
        }
        
        WebServices.postData(parameters: postData, endPoint: .images,loader: loader, success: {[weak self] (json) in
            guard let `self` = self else{return}
            let data = StockModel(withDictionary: json["data"])
            if self.stokPageNumber == 1{
                self.stockData = data
            }else{
                self.stockData.imagesInfoArr.append(contentsOf: data.imagesInfoArr)
                self.stockData.has_more = data.has_more
            }
            self.isDataLoading = false
            success(json)
        }) { (error) -> (Void) in
            self.isDataLoading = false
            _APP_ALERT.popAlert(message: error.localizedDescription, messageType: .error)
        }
    }
}

extension StockImagesViewModel {
    func getStockImages(isCat: Bool, query: String) {
        
    }
}

extension StockImagesViewModel {
    var numberOfImages: Int {
        return stockData.imagesInfoArr.count
    }
    
    func itemAtIndex(_ index: Int) -> StockImageInfoViewModel {
        return StockImageInfoViewModel(stockImageInfo: stockData.imagesInfoArr[index])
    }
}

struct StockImageInfoViewModel {
    let stockImageInfo: StockImageInfoModel!
}

extension StockImageInfoViewModel {
    var previewURL: String? {
        return self.stockImageInfo.previewURL
    }
    
    var largeImageURL: String? {
        return self.stockImageInfo.largeImageURL
    }
    
    var userImageURL: String? {
        return self.stockImageInfo.userImageURL
    }
    
    var type: String? {
        return self.stockImageInfo.type
    }
    
    var tags: String? {
        return self.stockImageInfo.tags
    }
    
    var views: String? {
        return self.stockImageInfo.views
    }
}
