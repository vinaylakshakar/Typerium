//
//  EffectInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct EffectInfoModel: Codable {
    let bringhtness: Double!
    let contrast: Double!
    let saturation: Double!
    let colorise: Double!
}

extension EffectInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        self.bringhtness = json["bringhtness"].double ?? 0
        self.contrast = json["contrast"].double ?? 2
        self.saturation = json["saturation"].double ?? 0
        self.colorise = json["colorise"].double ?? 0.5
    }
    
    static func create(effectAdjustment: (bringhtness: Float, contrast: Float, saturation: Float, colorise: Float)) -> EffectInfoModel {
        guard let effectInfoModel = EffectInfoModel(effectAdjustment: effectAdjustment) else {
            fatalError("Error in creating EffectInfoModel")
        }
        
        return effectInfoModel
    }
}

extension EffectInfoModel {
    init?(effectAdjustment: (bringhtness: Float, contrast: Float, saturation: Float, colorise: Float)) {
        self.bringhtness = Double(effectAdjustment.bringhtness)
        self.contrast = Double(effectAdjustment.contrast)
        self.saturation = Double(effectAdjustment.saturation)
        self.colorise = Double(effectAdjustment.colorise)
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getEffectObj() -> (bringhtness: Float, contrast: Float, saturation: Float, colorise: Float) {
        let effectInfo: (bringhtness: Float, contrast: Float, saturation: Float, colorise: Float) = (bringhtness: Float(self.bringhtness), contrast: Float(self.contrast), saturation: Float(self.saturation), colorise: Float(self.colorise))
        return effectInfo
    }
}
