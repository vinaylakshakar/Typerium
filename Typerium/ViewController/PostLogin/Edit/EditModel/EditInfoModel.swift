//
//  EditInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import SwiftyJSON

struct EditInfoModel: Codable {
    var shapes: [ShapeModel] = []
    var templates: [TemplateModel] = []
    var effectId: Int = 1
    var bgColor: ColorInfoModel!
    var bgImgURL: String = ""
    var isBgColorSelected: Bool = true
    var effectInfo: EffectInfoModel!
}

extension EditInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        if let shapeArr = json["shapes"].array {
            for shapeJson in shapeArr {
                self.shapes.append(ShapeModel(withDictionary: shapeJson))
            }
        }
        
        if let templateArr = json["templates"].array {
            for templateJson in templateArr {
                self.templates.append(TemplateModel(withDictionary: templateJson))
            }
        }
        
        self.effectId = json["effectId"].intValue
        
        if let colorDic = json["bgColor"].dictionaryObject {
            self.bgColor = ColorInfoModel.init(withDictionary: colorDic)
        }
        
        self.bgImgURL = json["bgImgURL"].stringValue
        self.isBgColorSelected = json["isBgColorSelected"].boolValue
        
        if let effectDic = json["effectInfo"].dictionaryObject {
            self.effectInfo = EffectInfoModel(withDictionary: effectDic)
        }
    }
    
    static func create(vm: EditVM, bgImage: String?) -> EditInfoModel {
        guard let editInfoModel = EditInfoModel(vm, bgImage: bgImage) else {
            fatalError("Error in creating EditInfoModel")
        }
        
        return editInfoModel
    }
}

extension EditInfoModel {
    init?(_ vm: EditVM, bgImage: String?) {
        for (_, shapeInfo) in vm.editShapesVMArr.enumerated() {
            let shapeModel = ShapeModel.create(vm: shapeInfo, frame: shapeInfo.shapeFrame, scale: Double(shapeInfo.shapeScaleVal), rotation: Double(shapeInfo.shapeRotationAngle), scaleFactor: Double(vm.scaleFactor))
            
            self.shapes.append(shapeModel)
        }
        
        for (_, templateInfo) in vm.editTemplateVMArr.enumerated() {
            let templateModel = TemplateModel.create(vm: templateInfo, frame: templateInfo.templateFrame, scale: Double(templateInfo.templateScaleVal), rotation: Double(templateInfo.templateRotationAngle), scaleFactor: Double(vm.scaleFactor))
            
            self.templates.append(templateModel)
        }
        
        if let colorHex = vm.backgroundColorOpacity.color.hexStringFromColor() {
            self.bgColor = ColorInfoModel.create(hexColor: colorHex, opacity: Double(vm.backgroundColorOpacity.opacityVal))
        }
        
        self.isBgColorSelected = vm.isBackgroundSetToColor
        self.effectInfo = EffectInfoModel.create(effectAdjustment: vm.effectAdjustment)
        self.effectId = Int(vm.effectID) ?? 0
        if bgImage != nil {
            self.bgImgURL = bgImage!
        }
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}
