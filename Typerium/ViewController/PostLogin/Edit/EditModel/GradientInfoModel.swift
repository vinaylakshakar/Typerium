//
//  GradientInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct GradientInfoModel: Codable {
    var startColor: String = ""
    var endColor: String = ""
    var gColor: String = ""
    var direction: Double = 1.0
}

extension GradientInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        self.startColor = json["startColor"].string ?? ""
        self.endColor = json["endColor"].string ?? ""
        self.gColor = json["gColor"].string ?? ""
        self.direction = json["direction"].double ?? 1.0
    }
    
    static func create(startColor: String, endColor: String, gColor: String, direction: Double) -> GradientInfoModel {
        guard let gModel = GradientInfoModel(startColor, endColor, gColor, direction) else {
            fatalError("Error in creating GradientInfoModel")
        }
        
        return gModel
    }
}

extension GradientInfoModel {
    init?(_ startColor: String, _ endColor: String, _ gColor: String, _ direction: Double) {
        self.startColor = startColor
        self.endColor = endColor
        self.gColor = gColor
        self.direction = direction
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getGradientObj() -> (startColor: UIColor, endColor: UIColor, gradientColor: UIColor, direction: CGFloat) {
        let directionVal = CGFloat(self.direction)
        let blurInfo: (startColor: UIColor, endColor: UIColor, gradientColor: UIColor, direction: CGFloat) = (startColor:  UIColor(self.startColor), endColor:  UIColor(self.endColor), gradientColor:  UIColor(self.gColor), direction: directionVal)
        return blurInfo
    }
}
