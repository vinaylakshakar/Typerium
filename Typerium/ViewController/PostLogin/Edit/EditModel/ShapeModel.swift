//
//  ShapeModel.swift
//  Typerium
//
//  Created by Admin on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

//g -> Gradient
struct ShapeModel: Codable {
    var id: Int = 1
    var isGColor: Bool = false
    var gDirection: Double = 1.0
    var shadowColor: ColorInfoModel!
    var shadowBlur: BlurInfoModel!
    var gColor: GradientInfoModel!
    var frame: FrameInfoModel!
    var scale: Double = 1.0
    var rotation: Double = 0.0
}

extension ShapeModel {
    init(withDictionary json: JSON) {
        self.id = json["id"].intValue
        self.isGColor = json["isGColor"].boolValue
        self.gDirection = json["gDirection"].doubleValue
        
        if let colorDic = json["shadowColor"].dictionaryObject {
            self.shadowColor = ColorInfoModel.init(withDictionary: colorDic)
        }
        
        if let colorDic = json["shadowBlur"].dictionaryObject {
            self.shadowBlur = BlurInfoModel.init(withDictionary: colorDic)
        }
        
        if let colorDic = json["gColor"].dictionaryObject {
            self.gColor = GradientInfoModel.init(withDictionary: colorDic)
        }
        
        if let frame = json["frame"].dictionaryObject {
            self.frame = FrameInfoModel.init(withDictionary: frame)
        }
        
        self.scale = json["scale"].doubleValue
        self.rotation = json["rotation"].doubleValue
    }
    
    static func create(vm: EditShapeVM, frame: CGRect, scale: Double, rotation : Double, scaleFactor: Double) -> ShapeModel {
        guard let shapeModel = ShapeModel(vm, frame: frame, scale: scale, rotation: rotation, scaleFactor: scaleFactor) else {
            fatalError("Error in creating ShapeModel")
        }
        
        return shapeModel
    }
}

extension ShapeModel {
    init?(_ vm: EditShapeVM, frame: CGRect, scale: Double, rotation : Double, scaleFactor: Double) {
        self.id = vm.imageId ?? 0
        self.isGColor = vm.isShapeGradientColor
        self.gDirection = Double(vm.shadowGradientColorDirectionSlider)
        
        if let colorHex = vm.shapesShadowColorOpacity.color.hexStringFromColor() {
            self.shadowColor = ColorInfoModel.create(hexColor: colorHex, opacity: Double(vm.shapesShadowColorOpacity.opacityVal))
        }
        
        if let colorHex = vm.shapesShadowBlur.color.hexStringFromColor() {
            self.shadowBlur = BlurInfoModel.create(hexColor: colorHex, radiusVal: Double(vm.shapesShadowBlur.radiusVal))
        }
        
        if let startColorHex = vm.shapesGradientColor.startColor.hexStringFromColor(), let endColorHex = vm.shapesGradientColor.endColor.hexStringFromColor(), let gColorHex = vm.shapesGradientColor.startColor.hexStringFromColor() {
            self.gColor = GradientInfoModel.create(startColor: startColorHex, endColor: endColorHex, gColor: gColorHex, direction: Double(vm.shapesGradientColor.direction))
        }
        
        self.frame = FrameInfoModel.create(x: Double(frame.origin.x), y: Double(frame.origin.y), w: Double(frame.size.width), h: Double(frame.size.height), scaleFactor: scaleFactor)
        
        self.scale = scale
        self.rotation = rotation
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
}

