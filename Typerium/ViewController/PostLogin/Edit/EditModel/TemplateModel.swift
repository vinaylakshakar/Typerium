//
//  TemplateModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

//g -> Gradient
struct TemplateModel: Codable {
    var id: Int = 0
    var strArr: [String] = []
    var color: ColorInfoModel!
    var shadowColor: ColorInfoModel!
    var shadowBlur: BlurInfoModel!
    var gColor: GradientInfoModel!
    var isGColor: Bool = false
    var textAssets: [String: Bool] = [:]
    var textAlignment: String = "center"
    var gDirection: Double = 1.0
    var fontName: String = ""
    
    var frame: FrameInfoModel!
    var scale: Double = 1.0
    var rotation: Double = 0.0
    
    var danielSubTemp: Int = 0
    var stylishSubTemp: Int = 0
    var labelSubTemp: Int = 0
    var isLabelBgBlack: Bool = true
}

extension TemplateModel {
    init(withDictionary json: JSON) {
        self.id = json["id"].intValue
        self.strArr = json["strArr"].arrayObject as? [String] ?? []
        
        if let colorDic = json["color"].dictionaryObject {
            self.color = ColorInfoModel.init(withDictionary: colorDic)
        }
        
        if let colorDic = json["shadowColor"].dictionaryObject {
            self.shadowColor = ColorInfoModel.init(withDictionary: colorDic)
        }
        
        if let colorDic = json["shadowBlur"].dictionaryObject {
            self.shadowBlur = BlurInfoModel.init(withDictionary: colorDic)
        }
        
        if let colorDic = json["gColor"].dictionaryObject {
            self.gColor = GradientInfoModel.init(withDictionary: colorDic)
        }
        
        self.isGColor = json["isGColor"].boolValue
        
        if let assets = json["textAssets"].dictionaryObject as? [String: Bool] {
            self.textAssets = assets
        }
        
        self.textAlignment = json["textAlignment"].stringValue
        self.gDirection = json["gDirection"].doubleValue
        self.fontName = json["fontName"].stringValue
        
        if let frame = json["frame"].dictionaryObject {
            self.frame = FrameInfoModel.init(withDictionary: frame)
        }
        
        self.scale = json["scale"].doubleValue
        self.rotation = json["rotation"].doubleValue
        
        self.danielSubTemp = json["danielSubTemp"].intValue
        self.stylishSubTemp = json["stylishSubTemp"].intValue
        self.labelSubTemp = json["labelSubTemp"].intValue
        self.isLabelBgBlack = json["isLabelBgBlack"].boolValue
    }
    
    static func create(vm: EditTextVM, frame: CGRect, scale: Double, rotation: Double, scaleFactor: Double) -> TemplateModel {
        guard let templateModel = TemplateModel(vm, frame: frame, scale: scale, rotation: rotation, scaleFactor: scaleFactor) else {
            fatalError("Error in creating TemplateModel")
        }
        
        return templateModel
    }
}

extension TemplateModel {
    init?(_ vm: EditTextVM, frame: CGRect, scale: Double, rotation: Double, scaleFactor: Double) {
        self.id = vm.id ?? 0
        self.strArr = vm.templateStringArra
        
        self.isGColor = vm.isTextGradientColor
        self.gDirection = Double(vm.textGradientColorDirectionSlider)
        
        if let colorHex = vm.textColorOpacity.color.hexStringFromColor() {
            self.color = ColorInfoModel.create(hexColor: colorHex, opacity: Double(vm.textColorOpacity.opacityVal))
        }
        
        if let colorHex = vm.textShadowColorOpacity.color.hexStringFromColor() {
            self.shadowColor = ColorInfoModel.create(hexColor: colorHex, opacity: Double(vm.textShadowColorOpacity.opacityVal))
        }
        
        if let colorHex = vm.textShadowBlur.color.hexStringFromColor() {
            self.shadowBlur = BlurInfoModel.create(hexColor: colorHex, radiusVal: Double(vm.textShadowBlur.radiusVal))
        }
        
        if let startColorHex = vm.textGradientColor.startColor.hexStringFromColor(), let endColorHex = vm.textGradientColor.endColor.hexStringFromColor(), let gColorHex = vm.textGradientColor.startColor.hexStringFromColor() {
            self.gColor = GradientInfoModel.create(startColor: startColorHex, endColor: endColorHex, gColor: gColorHex, direction: Double(vm.textGradientColor.direction))
        }
        
        self.frame = FrameInfoModel.create(x: Double(frame.origin.x), y: Double(frame.origin.y), w: Double(frame.size.width), h: Double(frame.size.height), scaleFactor: scaleFactor)
        
        self.scale = scale
        self.rotation = rotation
        self.fontName = vm.fontName
        
        textAssets["isBold"] = vm.templateTextAsset.isTextBold
        textAssets["isItalic"] = vm.templateTextAsset.isTextItalic
        textAssets["isUnderLine"] = vm.templateTextAsset.isTextUnderLine
        textAssets["isStrikeThrough"] = vm.templateTextAsset.isStrikeThrough
        
        if vm.templateTextAlignment.left == true {
            textAlignment = "left"
        } else if vm.templateTextAlignment.right == true {
            textAlignment = "right"
        } else if vm.templateTextAlignment.center == true {
            textAlignment = "center"
        }
        
        self.danielSubTemp = vm.selectedDanielSubTemp.rawValue
        self.stylishSubTemp = vm.selectedStylishTemplate.rawValue
        self.labelSubTemp = vm.selectedSlickLabelSubTemp.rawValue
        self.isLabelBgBlack = vm.isSlickLabelBlack
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getTextAssets() -> (isTextBold : Bool, isTextItalic : Bool, isTextUnderLine : Bool, isStrikeThrough : Bool) {
        let assetsInfo: (isTextBold: Bool, isTextItalic: Bool, isTextUnderLine: Bool, isStrikeThrough: Bool) = (isTextBold: self.textAssets["isBold"] ?? false, isTextItalic: self.textAssets["isItalic"] ?? false, isTextUnderLine: self.textAssets["isUnderLine"] ?? false, isStrikeThrough: self.textAssets["isStrikeThrough"] ?? false)
        
        return assetsInfo
    }
    
    func getAlignmentObj() -> (left : Bool, center : Bool, right : Bool) {
        let alignmentInfo: (left : Bool, center : Bool, right : Bool) = (left: textAlignment == "left", center : textAlignment == "center", right : textAlignment == "right")
        
        return alignmentInfo
    }
}
