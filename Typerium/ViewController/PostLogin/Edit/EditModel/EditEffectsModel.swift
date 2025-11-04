//
//  EditEffectsModel.swift
//  Typerium
//
//  Created by Admin on 04/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

struct EditEffectsModel {
    let quota_max : String
    let quota_remaining : String
    var has_more : Bool
    var imagesInfoArr = [ImageMode]()
}

extension EditEffectsModel {
    init(withDictionary dictionary: JSON) {
        quota_max = dictionary["quota_max"].stringValue
        quota_remaining = dictionary["quota_remaining"].stringValue
        has_more = dictionary["has_more"].boolValue
        imagesInfoArr = dictionary["hits"].arrayValue.map({ImageMode(with: $0)})
    }
}
