//
//  Edit_AddText.swift
//  Typerium
//
//  Created by Admin on 30/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

extension EditVC {
    @objc func addAndUpdateText(sender : UIGestureRecognizer){
        guard let viewTag = sender.view?.tag, editVM.selectedTemplateTag ==  viewTag else {
            return
        }
        let addVC = self.storyboard?.instantiateViewController(withIdentifier: "AddTextVC") as! AddTextVC
        if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms, let index = editVM.editTextVM.templateStringArra.firstIndex(where: { $0 == editVM.pictogramsText }){
            var textArr = editVM.editTextVM.templateStringArra
            textArr.remove(at: index)
            addVC.textString = textArr.joined(separator: " ")
        }else{
            addVC.textString = editVM.editTextVM.templateStringArra.joined(separator: " ")
        }
        addVC.delegate = self
        if let id = editVM.editTextVM.id{
            addVC.templateType = TemplateEnum(rawValue: id)
        }
        self.navigationController?.present(addVC, animated: true, completion: nil)
    }
    
    //MARK: - Set bold Style -
    @objc func setBold(sender:UIButton) {
        let fontDetail = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == editVM.editTextVM.fontName})
        
        if let data = fontDetail.first, let styleDic = data["style"] as? [String: String], Array(styleDic.keys).contains("Bold"){
            if editVM.editTextVM.templateTextAsset.isTextItalic, !Array(styleDic.keys).contains("BoldItalic"){
                return
            }
            modifyPerson { (editModel) in
                editModel.editTextVM.templateTextAsset.isTextBold = !editModel.editTextVM.templateTextAsset.isTextBold
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        }
    }

    
    //MARK: - set italic style -
    @objc func setItalic(sender:UIButton) {
        let fontDetail = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == editVM.editTextVM.fontName})
        
        if let data = fontDetail.first, let styleDic = data["style"] as? [String: String], Array(styleDic.keys).contains("Italic"){
            if editVM.editTextVM.templateTextAsset.isTextBold, !Array(styleDic.keys).contains("BoldItalic"){
                return
            }
            modifyPerson { (editModel) in
                editModel.editTextVM.templateTextAsset.isTextItalic = !editModel.editTextVM.templateTextAsset.isTextItalic
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        }
    }

    
    //MARK: - Set under line -
    @objc func setUnderLine(sender:UIButton) {
        modifyPerson { (editModel) in
            editModel.editTextVM.templateTextAsset.isTextUnderLine = !editModel.editTextVM.templateTextAsset.isTextUnderLine
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
        }
    }
    //MARK: - Set strike line -
    @objc func setStrikeLine(sender:UIButton) {
        modifyPerson { (editModel) in
            editModel.editTextVM.templateTextAsset.isStrikeThrough = !editModel.editTextVM.templateTextAsset.isStrikeThrough
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
        }
    }
    
    
    @objc func setTextLeftAlign(sender: UIButton){
        modifyPerson { (editModel) in
            editModel.editTextVM.templateTextAlignment.left = true
            editModel.editTextVM.templateTextAlignment.right = false
            editModel.editTextVM.templateTextAlignment.center = false
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
        }
    }
    
    @objc func setTextRightAlign(sender: UIButton){
        modifyPerson { (editModel) in
            editModel.editTextVM.templateTextAlignment.left = false
            editModel.editTextVM.templateTextAlignment.right = true
            editModel.editTextVM.templateTextAlignment.center = false
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
        }
    }
    
    @objc func setTextCenterAlign(sender: UIButton){
        modifyPerson { (editModel) in
            editModel.editTextVM.templateTextAlignment.left = false
            editModel.editTextVM.templateTextAlignment.right = false
            editModel.editTextVM.templateTextAlignment.center = true
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
        }
    }
    
}

extension EditVC : AddTextVCDelegate{
    func getAddedText(textString: String) {
        guard textString.lowercased() != editVM.defaultString.lowercased() || !editVM.editTextVM.templateStringArra.isEmpty else {
            return
        }
        //        setUpForSubTemplate()
        if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate || TemplateEnum(rawValue: id) == TemplateEnum.harder || TemplateEnum(rawValue: id) == TemplateEnum.style){
            updateTemplate(stringArr: [textString])
        } else if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.stylish || TemplateEnum(rawValue: id) == TemplateEnum.storms_Coming){
            updateTemplate(stringArr: [textString, ""])
        } else if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.writeTemplate{
            updateTemplate(stringArr: [textString])
        } else {
            let _ = calculateWordArrayForDaniel(str: textString, type: .defaultTemp, isEditText: true)
        }
        
    }
    
//    func setUpForSubTemplate()  {
//        if let id = editVM.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .simpleTextTemplate{
//            modifyPerson { (editModel) in
//                if editModel.editTextVM.selectedSubTemplate.getType() == SubTemplateForSimpleText.TempType.multipleLine.rawValue && editModel.editTextVM.selectedSubTemplate.subType() !=  SubTemplateForSimpleText.SubType.boarder_underLine.rawValue{
//                    let val = editModel.editTextVM.selectedSubTemplate.subType()
//                    print(val + 1)
//                    editModel.editTextVM.selectedSubTemplate = .temp(type: .multipleLine, subType: SubTemplateForSimpleText.SubType(rawValue: (val + 1)) ?? SubTemplateForSimpleText.SubType.simple)
//                    print(editModel.editTextVM.selectedSubTemplate)
//                    if editModel.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.simple.rawValue || editModel.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.boarder.rawValue {
//                        editModel.editTextVM.templateTextAsset.isTextUnderLine = false
//                    }else{
//                        editModel.editTextVM.templateTextAsset.isTextUnderLine = true
//                    }
//                }else if editModel.editTextVM.selectedSubTemplate.getType() == SubTemplateForSimpleText.TempType.sigleLine.rawValue && editModel.editTextVM.selectedSubTemplate.subType() !=  SubTemplateForSimpleText.SubType.boarder_underLine.rawValue{
//                    let val = editModel.editTextVM.selectedSubTemplate.subType()
//                    print(val + 1)
//                    editModel.editTextVM.selectedSubTemplate = .temp(type: .sigleLine, subType: SubTemplateForSimpleText.SubType(rawValue: (val + 1)) ?? SubTemplateForSimpleText.SubType.simple)
//                    print(editModel.editTextVM.selectedSubTemplate)
//                    if editModel.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.simple.rawValue || editModel.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.boarder.rawValue {
//                        editModel.editTextVM.templateTextAsset.isTextUnderLine = false
//                    }else{
//                        editModel.editTextVM.templateTextAsset.isTextUnderLine = true
//                    }
//                }else{
//                    if editModel.editTextVM.selectedSubTemplate.getType() == SubTemplateForSimpleText.TempType.multipleLine.rawValue{
//                        if editModel.editTextVM.templateStringArra.count < 3 && editModel.editTextVM.templateStringArra.count > 1{
//                            let val = editModel.editTextVM.templateStringArra.joined(separator: " ")
//                            editModel.editTextVM.copyTemplateStringArra = editModel.editTextVM.templateStringArra
//                            editModel.editTextVM.templateStringArra = [val]
//                            editModel.editTextVM.selectedSubTemplate = .temp(type: .sigleLine, subType: .simple)
//                        }else{
//                            editModel.editTextVM.selectedSubTemplate = .temp(type: .multipleLine, subType: .simple)
//                        }
//
//                    }else{
//                        editModel.editTextVM.templateStringArra = editModel.editTextVM.copyTemplateStringArra
//                        editModel.editTextVM.selectedSubTemplate = .temp(type: .multipleLine, subType: .simple)
//                    }
//                    editModel.editTextVM.templateTextAsset.isTextUnderLine = false
//                }
//            }
//        }
//    }
    
    func setUpForSubTemplate()  {
        if let id = editVM.editTextVM.id, let type = TemplateEnum(rawValue: id), (type == .simpleTextTemplate || type == .time_To_Shine || type == .fresh_Fruit_Juice || type == .wanted || type == .friends_Forever || type == .stranger){
            modifyPerson { (editModel) in
                let str = editModel.editTextVM.templateStringArra.joined(separator: " ")
                
                if editModel.editTextVM.selectedDanielSubTemp == .defaultTemp{
                    editModel.editTextVM.selectedDanielSubTemp = .largeLineOne
                }else if editModel.editTextVM.selectedDanielSubTemp == .largeLineOne{
                    editModel.editTextVM.selectedDanielSubTemp = .extraLine
                }else if editModel.editTextVM.selectedDanielSubTemp != .singleLine && str.count <= 15{
                    editModel.editTextVM.selectedDanielSubTemp = .singleLine
                }else{
                    editModel.editTextVM.selectedDanielSubTemp = .defaultTemp
                }
                
                editModel.editTextVM.templateStringArra = calculateWordArrayForDaniel(str: str, type: editModel.editTextVM.selectedDanielSubTemp)
            }
        }
    }
    
    func setUpForSubTemplateForStylish()  {
        if let id = editVM.editTextVM.id, let type = TemplateEnum(rawValue: id), (type == .stylish || type == .storms_Coming){
            modifyPerson { (editModel) in
                if editModel.editTextVM.selectedStylishTemplate == .temp1{
                    editModel.editTextVM.selectedStylishTemplate = .temp2
                }else if editModel.editTextVM.selectedStylishTemplate == .temp2{
                    editModel.editTextVM.selectedStylishTemplate = .temp3
                }else if editModel.editTextVM.selectedStylishTemplate == .temp3{
                    editModel.editTextVM.selectedStylishTemplate = .temp4
                }else{
                    editModel.editTextVM.selectedStylishTemplate = .temp1
                }
            }
        }
    }
    
    func setUpForSubTempForMultiLineTemplate()  {
        if let id = editVM.editTextVM.id, let type = TemplateEnum(rawValue: id), (type == .multiLineTemplate  || type == .harder || type == .style){
            modifyPerson { (editModel) in
                if let index = editModel.editTextVM.suffledSlicktemp.firstIndex(where: {$0.rawValue == editModel.editTextVM.selectedSlickLabelSubTemp.rawValue}),editModel.editTextVM.suffledSlicktemp.indices.contains(index + 1) {
                    editModel.editTextVM.selectedSlickLabelSubTemp = editModel.editTextVM.suffledSlicktemp[index + 1]
                }else{
                    editModel.editTextVM.selectedSlickLabelSubTemp = editModel.editTextVM.suffledSlicktemp[0]
                    editModel.editTextVM.isSlickLabelBlack = !editModel.editTextVM.isSlickLabelBlack
                }
                
                print(editModel.editTextVM.selectedSlickLabelSubTemp)
                
                if editModel.editTextVM.selectedSlickLabelSubTemp == .temp1{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = true
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp2{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = true
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp3{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp4{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp5{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = true
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp6{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = true
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp7{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp8{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp9{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = true
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp10{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = true
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp11{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp12{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp13{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = true
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp14{
                    editModel.editTextVM.templateTextAlignment.left = false
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = true
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp15{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }else if editModel.editTextVM.selectedSlickLabelSubTemp == .temp16{
                    editModel.editTextVM.templateTextAlignment.left = true
                    editModel.editTextVM.templateTextAlignment.center = false
                    editModel.editTextVM.templateTextAlignment.right = false
                }
                
                if editModel.editTextVM.isSlickLabelBlack{
                    editModel.editTextVM.textColorOpacity.color = .white
                }else{
                    editModel.editTextVM.textColorOpacity.color = .black
                }
                
//                if editModel.editTextVM.selectedSlickLabelSubTemp == .temp17 && editModel.editTextVM.textColorOpacity.color == UIColor.black{
//                    editModel.editTextVM.textColorOpacity.color = .white
//                }else if editModel.editTextVM.selectedSlickLabelSubTemp != .temp17 && editModel.editTextVM.textColorOpacity.color == UIColor.white{
//                    editModel.editTextVM.textColorOpacity.color = .black
//                }
                
                
                //                if editModel.editTextVM.templateTextAlignment.left{
                //                    editModel.editTextVM.templateTextAlignment.left = false
                //                    editModel.editTextVM.templateTextAlignment.center = false
                //                    editModel.editTextVM.templateTextAlignment.right = true
                //                }else if editModel.editTextVM.templateTextAlignment.right{
                //                    editModel.editTextVM.templateTextAlignment.left = false
                //                    editModel.editTextVM.templateTextAlignment.center = true
                //                    editModel.editTextVM.templateTextAlignment.right = false
                //                }else{
                //                    editModel.editTextVM.templateTextAlignment.left = true
                //                    editModel.editTextVM.templateTextAlignment.center = false
                //                    editModel.editTextVM.templateTextAlignment.right = false
                //                }
            }
        }
    }
}

extension EditVC : FontListProtocol{
    func getSelectedFont(name: String) {
        modifyPerson { (editModel) in
            editModel.editTextVM.fontName = name
             let fontDetail = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == editModel.editTextVM.fontName})
            if let fontDic = fontDetail.first, let style = fontDic["style"] as? String  {
                
                editModel.editTextVM.defaultFont = style
                
                if editVM.editTextVM.templateTextAsset.isTextItalic{
                    if let data = fontDetail.first, let styleDic = data["style"] as? [String: String], !Array(styleDic.keys).contains("Italic"){
                        editModel.editTextVM.templateTextAsset.isTextItalic = false
                    }
                }
                if editVM.editTextVM.templateTextAsset.isTextBold{
                    if let data = fontDetail.first, let styleDic = data["style"] as? [String: String], !Array(styleDic.keys).contains("Bold"){
                        editModel.editTextVM.templateTextAsset.isTextBold = false
                    }
                }
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        }
    }
    
    func goToFontCategory() {
           let template = self.storyboard?.instantiateViewController(withIdentifier: "FontCategoryVC") as! FontCategoryVC
           self.present(template, animated: true, completion: nil)
       }
}
