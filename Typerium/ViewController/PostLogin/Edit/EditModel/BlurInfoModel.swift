//
//  BlurInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct BlurInfoModel: Codable {
    var color: String = ""
    var radiusVal: Double = 1.0
}

extension BlurInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        self.color = json["color"].string ?? ""
        self.radiusVal = json["radiusVal"].double ?? 1.0
    }
    
    static func create(hexColor: String, radiusVal: Double) -> BlurInfoModel {
        guard let blurInfoModel = BlurInfoModel(hexColor: hexColor, radiusVal: radiusVal) else {
            fatalError("Error in creating BlurInfoModel")
        }
        
        return blurInfoModel
    }
}

extension BlurInfoModel {
    init?(hexColor: String, radiusVal: Double) {
        self.color = hexColor
        self.radiusVal = radiusVal
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getBlurObj() -> (color: UIColor, radiusVal: CGFloat) {
        let radiusVal = CGFloat(self.radiusVal)
        let blurInfo: (color: UIColor, radiusVal: CGFloat) = (color: UIColor(self.color), radiusVal: radiusVal)
        return blurInfo
    }
}
