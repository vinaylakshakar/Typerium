//
//  LayoutModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 28/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

struct LayoutModel: Codable {
    let colorStr : String?
    let displayStr : String?
    let height : Int?
    let isActive : Bool?
    let imageUrl : String?
    let rank : Int?
    let width : Int?
    var id: String? = nil
    var key: String? = nil
}

extension LayoutModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        colorStr = dictionary["cs"] as? String
        displayStr = dictionary["ds"] as? String
        height = dictionary["h"] as? Int
        isActive = dictionary["ia"] as? Bool
        imageUrl = dictionary["iu"] as? String
        rank = dictionary["r"] as? Int
        width = dictionary["w"] as? Int
        id = dictionary["id"] as? String
        key = dictionary["key"] as? String
    }
}
