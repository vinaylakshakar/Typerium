//
//  BackgroundImagesModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 17/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct BackgroundImagesModel {
    let quota_max : String
    let quota_remaining : String
    var has_more : Bool
    var imagesInfoArr = [ImageMode]()
}

extension BackgroundImagesModel {
    init(withDictionary dictionary: JSON) {
        quota_max = dictionary["quota_max"].stringValue
        quota_remaining = dictionary["quota_remaining"].stringValue
        has_more = dictionary["has_more"].boolValue
        imagesInfoArr = dictionary["hits"].arrayValue.map({ImageMode(with: $0)})
    }
}

class ImageMode {
    let image_url : String
    let thumbnail_url : String
    let is_premium : Bool
    let id : String
    init(with json : JSON) {
        image_url = json["image_url"].stringValue
        thumbnail_url = json["thumbnail_url"].stringValue
        is_premium = json["is_premium"].boolValue
        id = json["id"].stringValue
    }
}
