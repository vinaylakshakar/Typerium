//
//  StockImagesModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 17/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct StockModel {
    let quota_max : String
    let quota_remaining : String
    var has_more : Bool
    var imagesInfoArr = [StockImageInfoModel]()
}

extension StockModel {
    init(withDictionary dictionary: JSON) {
        quota_max = dictionary["quota_max"].stringValue
        quota_remaining = dictionary["quota_remaining"].stringValue
        has_more = dictionary["has_more"].boolValue
        imagesInfoArr = dictionary["hits"].arrayValue.map({StockImageInfoModel(withDictionary: $0)})
    }
}

struct StockImageInfoModel {
    let id : String
    let pageURL : String
    let type : String
    let tags : String
    let previewURL : String
    let previewWidth : String
    let previewHeight : String
    let webformatURL : String
    let webformatWidth : String
    let webformatHeight : String
    let largeImageURL : String
    let imageWidth : String
    let imageHeight : String
    let imageSize : String
    let views : String
    let downloads : String
    let favorites : String
    let likes : String
    let comments : String
    let user_id : String
    let user : String
    let userImageURL : String
}

extension StockImageInfoModel {
    init(withDictionary dictionary: JSON) {
        id = dictionary["id"].stringValue
        pageURL = dictionary["pageURL"].stringValue
        type = dictionary["type"].stringValue
        tags = dictionary["tags"].stringValue
        previewURL = dictionary["previewURL"].stringValue
        previewWidth = dictionary["previewWidth"].stringValue
        previewHeight = dictionary["previewHeight"].stringValue
        webformatURL = dictionary["webformatURL"].stringValue
        webformatWidth = dictionary["webformatWidth"].stringValue
        webformatHeight = dictionary["webformatHeight"].stringValue
        largeImageURL = dictionary["largeImageURL"].stringValue
        imageWidth = dictionary["imageWidth"].stringValue
        imageHeight = dictionary["imageHeight"].stringValue
        imageSize = dictionary["imageSize"].stringValue
        views = dictionary["views"].stringValue
        downloads = dictionary["downloads"].stringValue
        favorites = dictionary["favorites"].stringValue
        likes = dictionary["likes"].stringValue
        comments = dictionary["comments"].stringValue
        user_id = dictionary["user_id"].stringValue
        user = dictionary["user"].stringValue
        userImageURL = dictionary["userImageURL"].stringValue
    }
}
