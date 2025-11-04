//
//  ColorInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct ColorInfoModel: Codable {
    var color: String = ""
    var opacity: Double = 1.0
}

extension ColorInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        self.color = json["color"].stringValue
        self.opacity = json["opacity"].doubleValue
    }
    
    static func create(hexColor: String, opacity: Double) -> ColorInfoModel {
        guard let colorInfoModel = ColorInfoModel(hexColor: hexColor, opacity: opacity) else {
            fatalError("Error in creating ColorInfoModel")
        }
        
        return colorInfoModel
    }
}

extension ColorInfoModel {
    init?(hexColor: String, opacity: Double) {
        self.color = hexColor
        self.opacity = opacity
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getColorObj() -> (color: UIColor, opacityVal: CGFloat) {
        let opacityVal = CGFloat(self.opacity)
        
        let colorInfo: (color: UIColor, opacityVal: CGFloat) = (color: UIColor(self.color, alpha: opacityVal), opacityVal: opacityVal)
        
        return colorInfo
    }
}
