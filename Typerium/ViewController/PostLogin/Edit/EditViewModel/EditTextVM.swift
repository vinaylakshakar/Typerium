//
//  EditTextVM.swift
//  Typerium
//
//  Created by Admin on 19/07/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

struct EditTextVM {
    var id : Int? = nil
    var templateStringArra = [String]()
    var isFirstTime: Bool = true
    var copyTemplateStringArra = [String]()
    var selectedTemplateView = TextTemplet()
    var textColorOpacity : (color:UIColor, opacityVal : CGFloat) = (color:.black, opacityVal : 1.0)
    var textShadowColorOpacity : (color:UIColor, opacityVal : CGFloat) = (color:.black, opacityVal : 0.0)
    var textShadowBlur : (color:UIColor, radiusVal : CGFloat) = (color:.black, radiusVal : 0.0)
    var textGradientColor : (startColor:UIColor,endColor:UIColor, gradientColor:UIColor,direction : CGFloat) = (startColor:.black,endColor:.black, gradientColor:.black,direction : 1.0)
    var isTextGradientColor: Bool = false
    var templateTextAsset: (isTextBold : Bool, isTextItalic : Bool, isTextUnderLine : Bool, isStrikeThrough : Bool) = (isTextBold: false, isTextItalic : false, isTextUnderLine : false, isStrikeThrough : false)
    var templateTextAlignment: (left : Bool, center : Bool, right : Bool) = (left : false, center : true, right : false)
    var textGradientColorDirectionSlider: Float = 1

    var fontName: String = "kanon"
    var defaultFont: String = "kanon-Regular"
    
    var templateFrame: CGRect!
    var templateScaleVal: CGFloat = 1.0
    var templateRotationAngle: CGFloat = 0.0
    
    var selectedDanielSubTemp: subTempForDaniel = .defaultTemp
    var selectedStylishTemplate: SubTempForStylish = .temp1
    var selectedSlickLabelSubTemp: SlickLabelSubTemplate = .temp1
    var isSlickLabelBlack: Bool = true
    
    var suffledSlicktemp = SlickLabelSubTemplate.allCases.shuffled()
    var didMoveFirstTime: Bool = false
    var defaultTemplateString : [String] = ["Double Tap To Edit Text"]
    
    //Extra (Not Using Right now)
    var selectedSubTemplate: SubTemplateForSimpleText  = .temp(type: .multipleLine, subType: .simple)
}

extension  EditTextVM: Equatable {
    static func == (lhs: EditTextVM, rhs: EditTextVM) -> Bool {
        return lhs.templateStringArra == rhs.templateStringArra &&
            //    lhs.selectedTemplateView == rhs.selectedTemplateView &&
            lhs.textColorOpacity == rhs.textColorOpacity &&
            lhs.textShadowColorOpacity == rhs.textShadowColorOpacity &&
            lhs.textShadowBlur == rhs.textShadowBlur &&
            lhs.textGradientColor == rhs.textGradientColor &&
            lhs.isTextGradientColor == rhs.isTextGradientColor &&
            lhs.templateTextAsset == rhs.templateTextAsset &&
            lhs.templateTextAlignment == rhs.templateTextAlignment &&
            lhs.textGradientColorDirectionSlider == rhs.textGradientColorDirectionSlider &&
            lhs.fontName == rhs.fontName &&
            lhs.templateFrame == rhs.templateFrame &&
            lhs.selectedSubTemplate.subType() == rhs.selectedSubTemplate.subType() &&
            lhs.selectedSubTemplate.getType() == rhs.selectedSubTemplate.getType() &&
            lhs.selectedSlickLabelSubTemp == rhs.selectedSlickLabelSubTemp &&
            lhs.defaultFont == rhs.defaultFont &&
            lhs.selectedDanielSubTemp == rhs.selectedDanielSubTemp &&
            lhs.selectedStylishTemplate == rhs.selectedStylishTemplate &&
            lhs.didMoveFirstTime == rhs.didMoveFirstTime &&
            lhs.defaultTemplateString == rhs.defaultTemplateString &&
            lhs.fontName == rhs.fontName
    }
}
