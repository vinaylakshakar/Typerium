//
//  EditVC+TemplateCollectionDelegate.swift
//  Typerium
//
//  Created by Admin on 23/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

let usedEffectTag = 1003
//MARK:- ADD Template -
extension EditVC : TemplateCollectionDelegate {
    func getSelectedTemplate(id : Int) {
        let tempVm = editVM.editTemplateVMArr.filter({$0.id == id})
        if let tempId = tempVm.first?.id, let type = TemplateEnum(rawValue: tempId), (type == .simpleTextTemplate || type == .time_To_Shine || type == .fresh_Fruit_Juice || type == .wanted || type == .friends_Forever || type == .stranger), tempId == editVM.editTextVM.id{
            setUpForSubTemplate()
            return
        }else if let tempId = tempVm.first?.id, let type = TemplateEnum(rawValue: tempId), (type == .multiLineTemplate  || type == .harder || type == .style), tempId == editVM.editTextVM.id{
            setUpForSubTempForMultiLineTemplate()
            return
        }else if let tempId = tempVm.first?.id, let type = TemplateEnum(rawValue: tempId), (type == .stylish || type == .storms_Coming), tempId == editVM.editTextVM.id{
            setUpForSubTemplateForStylish()
            return
        }else if let tempId = tempVm.first?.id, let type = TemplateEnum(rawValue: tempId), type == .writeTemplate, let tempView = tempVm.first?.selectedTemplateView{
            updateSelectedTemplateView(view: tempView)
            return
        }else if !tempVm.isEmpty{
            return
        }
        
        addNewTemplate(id: id)
    }
    
    func updateTemplateForUndoRedo(editModel : EditVM) {
        if !editModel.editTemplateVMArr.indices.contains(editModel.selectedTemplateTag) { return }
        
        editModel.editTextVM.selectedTemplateView.tableView.reloadData()
        
        if let id = editVM.editTextVM.id,let type = TemplateEnum(rawValue: id){
            editModel.editTextVM.selectedTemplateView.setQuotesState(type)
        }
    }
    
    @objc func rotateViewPanGesture(_ recognizer: UIPanGestureRecognizer) {
        let viewTemplateType = editVM.editTextVM.selectedTemplateView
        touchLocation = recognizer.location(in: self.editView)
        let center = CalculateFunctions.CGRectGetCenter(viewTemplateType.frame)
        
        switch recognizer.state {
        case .began:
            deltaAngle = atan2(touchLocation!.y - center.y, touchLocation!.x - center.x) - CalculateFunctions.CGAffineTrasformGetAngle(viewTemplateType.transform)
            initialBounds = viewTemplateType.bounds
            initialDistance = CalculateFunctions.CGpointGetDistance(center, point2: touchLocation!)
            currentScale = Double(editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateScaleVal)
        case .changed:
            //Finding scale between current touchPoint and previous touchPoint
            let scale = sqrtf(Float(CalculateFunctions.CGpointGetDistance(center, point2: touchLocation!)) / Float(initialDistance!))
            let updatedScale = (currentScale ?? 1) + (Double(scale) - 1.0)
            
            let ang = atan2(touchLocation!.y - center.y, touchLocation!.x - center.x)
            let angleDiff = deltaAngle! - ang
            
//            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveEaseOut, animations:{
                let scalev = CGAffineTransform(scaleX: CGFloat(updatedScale), y: CGFloat(updatedScale))
                viewTemplateType.transform = scalev//.rotated(by: -angleDiff)
                viewTemplateType.layoutIfNeeded()
//            })
            viewTemplateType.setNeedsDisplay()
            
            let maxWidth = editVM.editTextVM.selectedTemplateView.originalFrame.width * 1.5
            if (maxWidth < viewTemplateType.frame.size.width){
                viewTemplateType.transform = .identity
                let previousScaleVal = editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateScaleVal
                let scalev = CGAffineTransform(scaleX: CGFloat(previousScaleVal), y: CGFloat(previousScaleVal))
                viewTemplateType.transform = scalev//.rotated(by: -angleDiff)
//                editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateRotationAngle = (-angleDiff)
                return
            }
            
            editVM.editTextVM.selectedTemplateView = viewTemplateType
            editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateScaleVal = CGFloat(updatedScale)
//            editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateRotationAngle = (-angleDiff)
        case .ended:
            modifyPerson { (editModel) in
                editModel.editTextVM.selectedTemplateView = viewTemplateType
                
                editModel.editTemplateVMArr[editVM.selectedShapeTag].templateScaleVal = editVM.editTemplateVMArr[editVM.selectedShapeTag].templateScaleVal
//                editModel.editTemplateVMArr[editVM.selectedShapeTag].templateRotationAngle = editVM.editTemplateVMArr[editVM.selectedShapeTag].templateRotationAngle
                editModel.editTextVM.didMoveFirstTime = true
            }
            editVM.editTextVM = editVM.editTemplateVMArr[editVM.selectedTemplateTag]
            editVM.editTextVM.selectedTemplateView.layoutIfNeeded()
        default:
            break
        }
    }
    
    @objc func handlePan(recognizer: UIPanGestureRecognizer) {
        guard let viewTag = recognizer.view?.tag, editVM.selectedTemplateTag ==  viewTag else {
            return
        }
        
        let translation = recognizer.translation(in: view)
        guard let gestureView = recognizer.view else {
            return
        }
        
        let gestureViewOrigin = CGPoint(x: gestureView.frame.origin.x + translation.x,
                                  y: gestureView.frame.origin.y + translation.y)
        
        let direction = recognizer.direction(in: self.view)
        
        if gestureViewOrigin.x < -(gestureView.frame.size.width/2) && direction.contains(.Left) {
            gestureView.center = CGPoint(x: 0,
                                         y: gestureView.center.y)
            recognizer.setTranslation(CGPoint.zero, in: view)
            return
        } else if let layoutWidth = layOutSize?.width, ((layoutWidth -  gestureView.frame.size.width/2) < gestureViewOrigin.x) && direction.contains(.Right) {
            gestureView.center = CGPoint(x: layoutWidth,
                                         y: gestureView.center.y)
            recognizer.setTranslation(CGPoint.zero, in: view)
            return
        } else if gestureViewOrigin.y < (-gestureView.frame.size.height/2) && direction.contains(.Up) {
            gestureView.center = CGPoint(x: gestureView.center.x,
                                         y: 0)
            recognizer.setTranslation(CGPoint.zero, in: view)
            return
        } else if let layoutHeight = layOutSize?.height, ((layoutHeight -  gestureView.frame.size.height/2) < gestureViewOrigin.y ) && direction.contains(.Down){
            gestureView.center = CGPoint(x: gestureView.center.x,
                                         y: layoutHeight)
            recognizer.setTranslation(CGPoint.zero, in: view)
            return
        }
        
        gestureView.center = CGPoint(x:gestureView.center.x + translation.x,
                                     y:gestureView.center.y + translation.y)
        if recognizer.state == .ended {
            modifyPerson { (editModel) in
                let scaleV = CGAffineTransform(scaleX: 1, y: 1)
                gestureView.transform = scaleV.rotated(by: 0)
                editModel.editTemplateVMArr[gestureView.tag].templateFrame = gestureView.frame
                editModel.editTextVM.didMoveFirstTime = true
            }
        }
        
        recognizer.setTranslation(CGPoint.zero, in: view)
    }
    
    @objc func handlePinch(recognizer: UIPinchGestureRecognizer) {
        guard let viewTag = recognizer.view?.tag, editVM.selectedTemplateTag ==  viewTag else {
            return
        }
        if recognizer.state == .began || recognizer.state == .changed{
            if let view = recognizer.view {
                let pinchScale: CGFloat = recognizer.scale
                view.transform = view.transform.scaledBy(x: pinchScale, y: pinchScale)
                
                let maxWidth = editVM.editTextVM.selectedTemplateView.originalFrame.width * 1.5
                
                if (maxWidth < view.frame.size.width){
                    view.transform = .identity
                    let previousScaleVal = editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateScaleVal
                    view.transform = view.transform.scaledBy(x: previousScaleVal, y: previousScaleVal)
                    recognizer.scale = 1.0
                    return
                }
                
                editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateScaleVal = CGFloat(view.transform.scaleValue)
                recognizer.scale = 1.0
                
            }
        } else if recognizer.state == .ended {
            modifyPerson { (editModel) in
                editModel.editTemplateVMArr[editModel.selectedTemplateTag].templateScaleVal = self.editVM.editTemplateVMArr[editModel.selectedTemplateTag].templateScaleVal
                editModel.editTextVM.didMoveFirstTime = true
            }
        }
    }
    @objc func handleRotate(recognizer: UIRotationGestureRecognizer) {
        guard let viewTag = recognizer.view?.tag, editVM.selectedTemplateTag ==  viewTag else {
            return
        }
        if recognizer.state == .began || recognizer.state == .changed{
            if let view = recognizer.view {
                let rotation: CGFloat = recognizer.rotation
                view.transform = view.transform.rotated(by: rotation)
                let angle = getRotateAngle(myView: view)
                editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateRotationAngle = angle
                recognizer.rotation = 0.0
                
            }
        } else if recognizer.state == .ended {
            modifyPerson { (editModel) in
                editModel.editTemplateVMArr[editModel.selectedTemplateTag].templateRotationAngle = editVM.editTemplateVMArr[editModel.selectedTemplateTag].templateRotationAngle
                editModel.editTextVM.didMoveFirstTime = true
            }
        }
    }
    
    @objc func singleTapGesture(recognizer: UITapGestureRecognizer) {
        if let view = recognizer.view as? TextTemplet {
            updateSelectedTemplateView(view: view)
        }
    }
    
    func updateSelectedTemplateView(view : UIView) {
        if editVM.editTemplateVMArr.isEmpty { return }
        ///When write template is selected
        if let tempId = editVM.editTextVM.id, let type = TemplateEnum(rawValue: tempId), type == .writeTemplate && editEffectType == .Write{
            return
        }
        /// When other templated is selected then we can cannot select write template
//        if let index = editVM.editTemplateArr.firstIndex(where: {$0.tag == view.tag}), let vmID = editVM.editTemplateVMArr[index].id, let type = TemplateEnum(rawValue: vmID), (type == .writeTemplate && editEffectType == .Templates) {
//            return
//        }
        
        modifyPerson { (editModel) in
            if let index = editModel.editTemplateArr.firstIndex(where: {$0.tag == view.tag}) {
                editModel.selectedTemplateTag = index
            }
            
            editModel.isShapeSelected = false
            editModel.editTextVM.selectedTemplateView.prepareForSelection(false)
            
            editModel.editTextVM = editVM.editTemplateVMArr[editModel.selectedTemplateTag]
            editModel.editTextVM.selectedTemplateView = editVM.editTemplateArr[editModel.selectedTemplateTag]
            editModel.editTextVM.selectedTemplateView.prepareForSelection(true)
            editModel.editTextVM.selectedTemplateView.setNeedsDisplay()
        }
        
        effectCollectionView.reloadData()
    }
    
    
    func addUpdateTemplateObject(editModel : EditVM) {
        for view in editView.subviews {
            (view as? TextTemplet)?.dottedView.deleteDrawing()
            (view as? TextTemplet)?.dragBtn.isHidden = true
            (view as? TextTemplet)?.copyBtn.isHidden = true
            (view as? TextTemplet)?.crossBtn.isHidden = true
            
            if view.tag == editModel.editTextVM.selectedTemplateView.tag , view.isKind(of: TextTemplet.self) {
                view.removeFromSuperview()
            } else if !editVM.editTemplateArr.contains(where: {$0.tag == view.tag}), view.isKind(of: TextTemplet.self) {
                view.removeFromSuperview()
            } else if editVM.editTemplateArr.contains(where: {$0.tag == view.tag}), view.isKind(of: TextTemplet.self) {
                if let index = editModel.editTemplateArr.firstIndex(where: {$0.tag == view.tag}){
                    editVM.editTemplateArr[index] = view as! TextTemplet
                }
            }
        }
        
        if !editVM.editTemplateVMArr.indices.contains(editVM.selectedTemplateTag) { return }
        updateReplaceTextView(index: editVM.selectedTemplateTag, editModel: editModel)
        editModel.editTextVM.selectedTemplateView.layoutIfNeeded()
    }
}

extension EditVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateStringArra.isEmpty ? editVM.editTextVM.defaultTemplateString.count  :  editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateStringArra.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TextLabelCell", for: indexPath) as! TextLabelCell
        if !editVM.editTemplateArr.isEmpty {
            let temp = editVM.editTemplateArr[editVM.selectedTemplateTag]
            if tableView == temp.tableView {
                if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms && !editVM.editTextVM.templateStringArra.isEmpty && editVM.editTextVM.templateStringArra[indexPath.row].count == 1 {
                    cell.titleLbl.text = editVM.editTextVM.templateStringArra[indexPath.row]
                    cell.titleLbl.font = UIFont(name: "Assemblage-Dingbats", size: 100)
                } else if editVM.editTextVM.templateStringArra.isEmpty, let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms && !editVM.editTextVM.defaultTemplateString.isEmpty && editVM.editTextVM.defaultTemplateString.indices.contains(indexPath.row) && editVM.editTextVM.defaultTemplateString[indexPath.row].count == 1 {
                    cell.titleLbl.text = editVM.editTextVM.defaultTemplateString[indexPath.row]
                    cell.titleLbl.font = UIFont(name: "Assemblage-Dingbats", size: 100)
                } else {
                    if editVM.editTextVM.templateStringArra.isEmpty {
                        UpdateTextUnderlineForCell(editModel: editVM, titleLbl: cell.titleLbl, text: editVM.editTextVM.defaultTemplateString[indexPath.row].trimmingCharacters(in: .whitespacesAndNewlines).uppercased())
                    } else if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.simpleTextTemplate || TemplateEnum(rawValue: id) == TemplateEnum.time_To_Shine || TemplateEnum(rawValue: id) == TemplateEnum.fresh_Fruit_Juice || TemplateEnum(rawValue: id) == TemplateEnum.wanted || TemplateEnum(rawValue: id) == TemplateEnum.friends_Forever || TemplateEnum(rawValue: id) == TemplateEnum.stranger) {
                        UpdateTextUnderlineForCell(editModel: editVM, titleLbl: cell.titleLbl, text: editVM.editTextVM.templateStringArra[indexPath.row].trimmingCharacters(in: .whitespacesAndNewlines))
                    } else {
                        UpdateTextUnderlineForCell(editModel: editVM, titleLbl: cell.titleLbl, text: editVM.editTextVM.templateStringArra[indexPath.row].trimmingCharacters(in: .whitespacesAndNewlines).uppercased())
                    }
                    let fontDetail = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == editVM.editTextVM.fontName})
                    if let data = fontDetail.first, let styleDic = data["style"] as? [String: String] {
                        let style = Array(styleDic.keys)
                        if editVM.editTextVM.templateTextAsset.isTextItalic {
                            if editVM.editTextVM.templateTextAsset.isTextBold {
                                cell.titleLbl.font = !editVM.editTextVM.fontName.isEmpty ? UIFont(name: "\(styleDic["BoldItalic"]!)", size: cell.titleLbl.actualFontSize.0):UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize.0)
                            } else {
                                cell.titleLbl.font = !editVM.editTextVM.fontName.isEmpty ? UIFont(name: "\(styleDic["Italic"]!)", size: cell.titleLbl.actualFontSize.0):UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize.0)
                            }
                        } else {
                            if editVM.editTextVM.templateTextAsset.isTextBold{
                                cell.titleLbl.font = !editVM.editTextVM.fontName.isEmpty ? UIFont(name: "\(styleDic["Bold"]!)", size: cell.titleLbl.actualFontSize.0):UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize.0)
                            } else {
                                if style.contains("Regular") {
                                    cell.titleLbl.font = !editVM.editTextVM.fontName.isEmpty ? UIFont(name: "\(styleDic["Regular"]!)", size: cell.titleLbl.actualFontSize.0):UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize.0)
                                }
                                
                            }
                        }
                    } else {
                        //might change in future.: cell.titleLbl.font = !editVM.editTextVM.fontName.isEmpty ? UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize):UIFont(name: editVM.editTextVM.defaultFont, size: cell.titleLbl.actualFontSize)
                        cell.titleLbl.font = UIFont(name: editVM.editTextVM.defaultFont, size: 30.0)
                    }
                }
                
                //template
                cell.titleLbl.textColor = editVM.editTextVM.textColorOpacity.color.withAlphaComponent(editVM.editTextVM.textColorOpacity.opacityVal)
                editVM.editTextVM.selectedTemplateView.lowerHorizontalImageView.tintColor = editVM.editTextVM.textColorOpacity.color.withAlphaComponent(editVM.editTextVM.textColorOpacity.opacityVal)
                editVM.editTextVM.selectedTemplateView.upperHorizontalImageView.tintColor = editVM.editTextVM.textColorOpacity.color.withAlphaComponent(editVM.editTextVM.textColorOpacity.opacityVal)
                //Shadow
                let textColor = editVM.editTextVM.textColorOpacity.color.withAlphaComponent(editVM.editTextVM.textColorOpacity.opacityVal)
                cell.titleLbl.UILableTextShadow(color: textColor, opacity: editVM.editTextVM.textShadowColorOpacity.opacityVal, shadowColor: editVM.editTextVM.textShadowColorOpacity.color, shadowBlurRadius: editVM.editTextVM.textShadowBlur.radiusVal)
                //Gradient Color
                if editVM.editTextVM.isTextGradientColor {
                    let gradientImage = UIImage.gradientImageWithBounds(bounds: cell.titleLbl.bounds, colors: [editVM.editTextVM.textGradientColor.startColor.cgColor, editVM.editTextVM.textGradientColor.endColor.cgColor],point: Double(editVM.editTextVM.textGradientColorDirectionSlider))
                    cell.titleLbl.textColor = UIColor.init(patternImage: gradientImage)
                }
                
                if editVM.editTextVM.templateTextAlignment.left {
                    cell.titleLbl.textAlignment = .left
                } else if editVM.editTextVM.templateTextAlignment.right {
                    cell.titleLbl.textAlignment = .right
                } else {
                    cell.titleLbl.textAlignment = .center
                }
                if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate || TemplateEnum(rawValue: id) == TemplateEnum.harder || TemplateEnum(rawValue: id) == TemplateEnum.style) {
                    if editVM.editTextVM.isSlickLabelBlack {
                        editVM.editTextVM.selectedTemplateView.innerView.backgroundColor = .black
                    } else {
                        editVM.editTextVM.selectedTemplateView.innerView.backgroundColor = .white
                    }
                    if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate){
                        cell.titleLbl.font = UIFont(name: editVM.editTextVM.selectedSlickLabelSubTemp.fontName, size: editVM.editTextVM.selectedSlickLabelSubTemp.fontSize)
                    }else{
                        print(editVM.editTextVM.defaultFont)
                        cell.titleLbl.font = UIFont(name: editVM.editTextVM.defaultFont, size: editVM.editTextVM.selectedSlickLabelSubTemp.fontSize)
                    }
                    cell.titleLbl.addCharacterSpacing()
                    cell.titleLbl.numberOfLines = 0
                    cell.titleLbl.adjustsFontSizeToFitWidth = false
                } else if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.stylish || TemplateEnum(rawValue: id) == TemplateEnum.storms_Coming) {
                    editVM.editTextVM.selectedTemplateView.innerView.backgroundColor = .clear
                    cell.titleLbl.text = cell.titleLbl.text?.capitalized
                    cell.titleLbl.font = cell.titleLbl.font.withSize(22)
                    cell.titleLbl.numberOfLines = 0
                    cell.titleLbl.adjustsFontSizeToFitWidth = false
                    if indexPath.row == 1{
                        cell.titleLbl.attributedText = editVM.editTextVM.selectedStylishTemplate.imageName
                    }else{
                        cell.titleLbl.lineSpacing(with: 10)
                    }
                    
                } else if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.writeTemplate {
                    editVM.editTextVM.selectedTemplateView.innerView.backgroundColor = .clear
                    cell.titleLbl.text = cell.titleLbl.text?.capitalized
                    cell.titleLbl.font = cell.titleLbl.font.withSize(22)
                    cell.titleLbl.numberOfLines = 0
                    cell.titleLbl.adjustsFontSizeToFitWidth = false
                } else {
                    var size: CGSize = .zero
                    if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.simpleTextTemplate || TemplateEnum(rawValue: id) == TemplateEnum.time_To_Shine || TemplateEnum(rawValue: id) == TemplateEnum.fresh_Fruit_Juice || TemplateEnum(rawValue: id) == TemplateEnum.wanted || TemplateEnum(rawValue: id) == TemplateEnum.friends_Forever || TemplateEnum(rawValue: id) == TemplateEnum.stranger) {
                        let (fontSize, cellSize) = cell.titleLbl.actualFontSize
                        cell.titleLbl.font = cell.titleLbl.font.withSize(fontSize)
                        size = cellSize
                    }
                    
                    editVM.editTextVM.selectedTemplateView.innerView.backgroundColor = .clear
                    cell.titleLbl.numberOfLines = 1
                    //                cell.titleLbl.textColor = .white
                    cell.titleLbl.adjustsFontSizeToFitWidth = true
                    cell.titleLbl.minimumScaleFactor = 0.1
                    
                    let temp = editVM.editTemplateArr[editVM.selectedTemplateTag]
                    let padding: CGFloat = 100.0
                    if editVM.editTextVM.templateStringArra.isEmpty {
                        if indexPath.row == 0 {
                            temp.frame.size.height = size.height + (editVM.editTextVM.defaultTemplateString.count == 1 ? 45 : padding)
                        } else {
                            temp.frame.size.height += size.height - 60
                        }
                    } else if indexPath.row == 0 {
                        temp.frame.size.height = size.height + (editVM.editTextVM.templateStringArra.count == 1 ? 45 : padding)
                    } else if editVM.editTextVM.templateStringArra.count - 1 == indexPath.row || (editVM.editTextVM.templateStringArra.isEmpty && editVM.editTextVM.defaultTemplateString.count - 1 == indexPath.row) {
                        temp.frame.size.height += size.height - 60
                    } else {
                        temp.frame.size.height += size.height
                    }
                    
                    temp.layoutIfNeeded()
                    temp.setNeedsDisplay()
                    editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateFrame = temp.frame
                }
            }
        }
        
        return cell
    }
    
        
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        tableView.layoutIfNeeded()
        let contentSize: CGSize = tableView.contentSize
        print("........... val\(contentSize.height)")
        if !editVM.editTemplateArr.isEmpty {
            let temp = editVM.editTemplateArr[editVM.selectedTemplateTag]
            if tableView == temp.tableView {
                let padding: CGFloat = 44.0
                if let id = editVM.editTextVM.id, ((TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate || TemplateEnum(rawValue: id) == TemplateEnum.harder || TemplateEnum(rawValue: id) == TemplateEnum.style) || (TemplateEnum(rawValue: id) == TemplateEnum.stylish || TemplateEnum(rawValue: id) == TemplateEnum.storms_Coming) || (TemplateEnum(rawValue: id) == TemplateEnum.writeTemplate)) {
                    temp.frame.size.height = contentSize.height + padding
                } else {
                    if let cell1 = cell as? TextLabelCell {
                        if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.simpleTextTemplate || TemplateEnum(rawValue: id) == TemplateEnum.time_To_Shine || TemplateEnum(rawValue: id) == TemplateEnum.fresh_Fruit_Juice || TemplateEnum(rawValue: id) == TemplateEnum.wanted || TemplateEnum(rawValue: id) == TemplateEnum.friends_Forever || TemplateEnum(rawValue: id) == TemplateEnum.stranger) {
                            if editVM.editTextVM.templateStringArra.isEmpty {
                                temp.frame.size.width = cell1.titleLbl.intrinsicContentSize.width + 64
                            } else {
                                temp.frame.size.width = cell1.titleLbl.intrinsicContentSize.width + 64
                            }
                        } else {
                            temp.frame.size.width = cell1.titleLbl.intrinsicContentSize.width + 32
                        }
                        
                    }
                }
                
                if editVM.editTextVM.templateStringArra.isEmpty && !editVM.editTextVM.didMoveFirstTime{
                    temp.center = CGPoint(x: self.editView.bounds.midX,
                                          y: self.editView.bounds.midY)
                }
                
                temp.layoutIfNeeded()
                temp.setNeedsDisplay()
                editVM.editTemplateVMArr[editVM.selectedTemplateTag].templateFrame = temp.frame
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if let id = editVM.editTextVM.id, (TemplateEnum(rawValue: id) == TemplateEnum.stylish) && indexPath.row == 0 {
            let size = CGSize(width: tableView.width, height: 1000)
            let options = NSStringDrawingOptions.usesFontLeading.union(.usesLineFragmentOrigin)
            let estimatedFrame = NSString(string: editVM.editTextVM.templateStringArra.first ?? "").boundingRect(with: size, options: options, attributes: [NSAttributedString.Key.font:  UIFont(name: editVM.editTextVM.defaultFont, size: 22) ?? UIFont.systemFont(ofSize: 22)], context: nil)
            let val = estimatedFrame.height/22
            let paddingHeight = (val+1) * 22
            return (estimatedFrame.height + CGFloat(paddingHeight))
        }
        
        return UITableView.automaticDimension
    }
    
    //MARK: - getRowHeight -
    func getRowHeight(indexPath : IndexPath) -> CGFloat {
        if let index  = editView.subviews.firstIndex(where: {$0.tag == 420}) {
            if let templetView = editView.subviews[index] as? DummyView {
                templetView.isHidden = true
                templetView.frame.size.width = 200//editVM.isLargeWidth ? 250 : 150
                templetView.titleLbl.text = editVM.editTextVM.templateStringArra[indexPath.row].trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                
                if indexPath.row == (editVM.editTextVM.templateStringArra.count - 1){
                    templetView.titleLbl.numberOfLines = 0
                    templetView.titleLbl.adjustsFontSizeToFitWidth = true
                    templetView.titleLbl.minimumScaleFactor = 0.5
                    templetView.titleLbl.font = UIFont(name: "Courier", size: 10)
                } else {
                    templetView.titleLbl.numberOfLines = 1
                    templetView.titleLbl.adjustsFontSizeToFitWidth = true
                    templetView.titleLbl.minimumScaleFactor = 0.1
                }
                return templetView.titleLbl.actualFontSize.0
                //templetView.titleLbl.actualFontSize > 80 ? charCount > 3 ? 50 : 60 : templetView.titleLbl.actualFontSize > 70 ? 50 : templetView.titleLbl.actualFontSize < 50 ? 30 : 20
            } else {
                return UITableView.automaticDimension
            }
        } else {
            return UITableView.automaticDimension
        }
    }
    
    //MARK: - addTempletForTextView -
    func addTempletForTextView(id : Int) {
        let templetView = Bundle.main.loadNibNamed("TextTemplet", owner: nil, options: nil)?.first as! TextTemplet
        templetView.tag = editVM.editTemplateArr.isEmpty ? 0 : editVM.editTemplateArr.count
        
        templetView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        templetView.clipsToBounds = true
        templetView.tableView.register(UINib(nibName: "TextLabelCell", bundle: Bundle.main), forCellReuseIdentifier: "TextLabelCell")
        
//        templetView.frame.size.width = 200//editVM.isLargeWidth ? 250 : 150
        //        templetView.frame.size.height = 300
        
        let singleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.singleTapGesture(recognizer:)))
        singleTapGesture.numberOfTapsRequired = 1
        templetView.addGestureRecognizer(singleTapGesture)
        
        let doubleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(addAndUpdateText(sender:)))
        doubleTapGesture.numberOfTapsRequired = 2
        templetView.addGestureRecognizer(doubleTapGesture)
        
        singleTapGesture.require(toFail: doubleTapGesture)
        
        let pangesture : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(recognizer:)))
        pangesture.minimumNumberOfTouches = 1
        pangesture.maximumNumberOfTouches = 1
        templetView.addGestureRecognizer(pangesture)
        
        let pinchgesture : UIPinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(recognizer:)))
        pinchgesture.delegate = self
        templetView.addGestureRecognizer(pinchgesture)
        
        let rotationgesture : UIRotationGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(handleRotate(recognizer:)))
        rotationgesture.delegate = self
        templetView.addGestureRecognizer(rotationgesture)
        
        
        let pangestureForBtn : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(rotateViewPanGesture(_:)))
        templetView.dragBtn.addGestureRecognizer(pangestureForBtn)
        
        if let type = TemplateEnum(rawValue: id){
            templetView.setQuotesState(type)
        }
        
        editView.addSubview(templetView)
        editView.isUserInteractionEnabled = true
        templetView.copyBtn.addTarget(self, action: #selector(copyTemplate(sender:)), for: .touchUpInside)
        templetView.crossBtn.addTarget(self, action: #selector(deleteTextTemplate), for: .touchUpInside)
        editVM.editTextVM.id = id
        editVM.editTextVM.selectedTemplateView = templetView
        
       if let index = editVM.editTextVM.templateStringArra.firstIndex(where: { $0 == editVM.pictogramsText }){
        editVM.editTextVM.templateStringArra.remove(at: index)
       }
        
        modifyPerson { (editModel) in
            var edit = EditTextVM()
            edit.selectedTemplateView = templetView
            editModel.selectedTemplateTag = editVM.editTemplateArr.isEmpty ? 0 : editVM.editTemplateArr.count
            editModel.editTextVM = edit
            editModel.editTextVM.id = id
            editModel.editTextVM.selectedTemplateView.dottedView.drawDottedBoarder()
            editModel.editTextVM.selectedTemplateView.dragBtn.isHidden = false
            editModel.editTextVM.selectedTemplateView.copyBtn.isHidden = false
            editModel.editTextVM.selectedTemplateView.crossBtn.isHidden = false
            if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .simpleTextTemplate{
                editModel.editTextVM.defaultFont = "PincoyaBlackPro-Italic"
                editModel.editTextVM.fontName = "PincoyaBlackPro-Italic"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .wanted{
                editModel.editTextVM.defaultFont = "TriumpRgRock-05"
                editModel.editTextVM.fontName = "TriumpRgRock-05"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .friends_Forever{
                editModel.editTextVM.defaultFont = "Sunset Hill"
                editModel.editTextVM.fontName = "Sunset Hill"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .stranger{
                editModel.editTextVM.defaultFont = "Dimensions_500I"
                editModel.editTextVM.fontName = "Dimensions_500I"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .time_To_Shine{
                editModel.editTextVM.defaultFont = "Courtney"
                editModel.editTextVM.fontName = "Courtney"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .fresh_Fruit_Juice{
                editModel.editTextVM.defaultFont = "DarwinProRd-Black"
                editModel.editTextVM.fontName = "DarwinProRd-Black"
                editModel.editTextVM.defaultTemplateString = calculateWordArrayForDaniel(str: editModel.defaultString, type: .extraLine)
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .multiLineTemplate{
                editModel.editTextVM.defaultFont = "Arquitecta-Light"
                editModel.editTextVM.fontName = "Arquitecta-Light"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
                if editModel.editTextVM.isSlickLabelBlack{
                    editModel.editTextVM.textColorOpacity.color = .white
                }
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .style{
                editModel.editTextVM.defaultFont = "GabrielaStencil-Black"
                editModel.editTextVM.fontName = "GabrielaStencil-Black"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
                if editModel.editTextVM.isSlickLabelBlack{
                    editModel.editTextVM.textColorOpacity.color = .white
                }
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .harder{
                editModel.editTextVM.defaultFont = "Versus-Black"
                editModel.editTextVM.fontName = "Versus-Black"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
                if editModel.editTextVM.isSlickLabelBlack{
                    editModel.editTextVM.textColorOpacity.color = .white
                }
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .stylish{
                editModel.editTextVM.defaultFont = "Ragazza-Script"
                editModel.editTextVM.fontName = "Ragazza-Script"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .storms_Coming{
                editModel.editTextVM.defaultFont = "D.I.Y.Time-Brush"
                editModel.editTextVM.fontName = "D.I.Y.Time-Brush"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
            }else if let id = editModel.editTextVM.id, let type = TemplateEnum(rawValue: id), type == .writeTemplate{
                editModel.editTextVM.defaultFont = "F37Ginger-Regular"
                editModel.editTextVM.fontName = "F37Ginger-Regular"
                editModel.editTextVM.templateTextAsset.isTextUnderLine = false
                editModel.editTextVM.defaultTemplateString = [editModel.defaultString]
            }else{
                editModel.editTextVM.defaultTemplateString = calculateWordForDefaultArray(str: editModel.defaultString)
            }
            if let id = editModel.editTextVM.id,let type = TemplateEnum(rawValue: id){
                editModel.editTextVM.selectedTemplateView.setQuotesState(type)
            }
            
            editModel.editTemplateArr.append(templetView)
            editModel.editTextVM.templateFrame = templetView.frame
            editModel.editTemplateVMArr.append(editModel.editTextVM)
            templetView.tableView.delegate = self
            templetView.tableView.dataSource = self
        }
    }
    
    func addNewTemplate(id : Int ) {
        //        editVM.isLargeWidth = !editVM.isLargeWidth
        //        if !editVM.editTemplateArr.isEmpty{return}
        addTempletForTextView(id: id)
//        let templetView = Bundle.main.loadNibNamed("DummyView", owner: nil, options: nil)?.first as! DummyView
//        templetView.isHidden = true
//        templetView.tag = 420
//        editView.addSubview(templetView)
    }
    
    
    func calculateWordArray(str : String ) {
        let editString = str.trimmingCharacters(in: .whitespacesAndNewlines)
        var newData = [String]()
        var wrldArray = editString.isEmpty ? editVM.defaultString.components(separatedBy: " ") : editString.components(separatedBy: " ")
        var stringCount = 0
        var totalRows = 5
        guard wrldArray.count > 1 else {
            newData = wrldArray
            totalRows = 1
            if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms{
                editVM.pictogramsText = "1"
                newData.insert(editVM.pictogramsText, at: totalRows/2)
            }
            self.updateTemplate(stringArr: newData)
            return
        }
        
        while wrldArray.count > 0 {
            let intIndex  = 1
            
            let stringLine = wrldArray[0..<min(intIndex,wrldArray.count)]
            wrldArray.removeSubrange(0..<min(intIndex,wrldArray.count))
            let line = stringLine.first!.trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard newData.count > 0 else {
                newData.append(line)
                continue
            }
            let val = newData.last!
            let newLine = "\(val.trimmingCharacters(in: .whitespacesAndNewlines)) \(line)"
            
            let newStringVal = "\(newLine) \(wrldArray.joined(separator: " "))"
            let rowNum = newData.count - 1
            
            if editString.count <= 5 {
                newData[(newData.count - 1)] = newLine
                continue
            }
            
            editVM.pictogramsText = "C"
            if editString.count <= 15 {
                totalRows = 2
                editVM.pictogramsText = "n"
            } else if editString.count <= 30 {
                totalRows = 3
                editVM.pictogramsText = "k"
            } else if editString.count <= 45 {
                totalRows = 4
                editVM.pictogramsText = "Q"
            }
            
            stringCount = self.totalcharacterCount(totalCount: newStringVal.count, totalRow: totalRows - rowNum)
            if newLine.count <= stringCount {
                newData[(newData.count - 1)] = newLine
            } else if newData.count == totalRows {
                newData[(newData.count - 1)] = newLine
            } else {
                newData.append(line)
            }
        }
        if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms{
//            editVM.pictogramsText = "\(totalRows)"
            newData.insert(editVM.pictogramsText, at: totalRows/2)
        }
        self.updateTemplate(stringArr: newData)
    }
    
    
    func totalcharacterCount(totalCount : Int, totalRow: Int) -> Int {
        var rowCharCount = totalCount / totalRow
        if totalRow == 1 {
            return totalCount
        }
        
        if totalRow == 2 {
            return totalCount/2 + totalCount/6
        }
        
        for _ in 1...10 {
            rowCharCount += 1
            let val = Double(totalCount) / Double(rowCharCount)
            
            if val <= Double(totalRow - 1) {
                break
            }
        }
        
        return rowCharCount - 1
    }
    
    func calculateWordArrayForDaniel(str: String, type: subTempForDaniel, isEditText: Bool = false) -> [String] {
        let editString = str.trimmingCharacters(in: .whitespacesAndNewlines)
        var newData = [String]()
        var wrldArray = editString.isEmpty ? editVM.defaultString.components(separatedBy: " ") : editString.components(separatedBy: " ")
        var stringCount = 0
        var totalRows = 5
        guard wrldArray.count > 1 else {
            newData = wrldArray
            totalRows = 1
            return newData
        }
        
        if type == .singleLine {
            newData = [editString]
            return newData
        }
        
        while wrldArray.count > 0 {
            let stringLine = wrldArray[0]
            wrldArray.removeFirst()
            let line = stringLine.trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard newData.count > 0 else {
                newData.append(line)
                continue
            }
            let val = newData.last!
            let newLine = "\(val.trimmingCharacters(in: .whitespacesAndNewlines)) \(line)"
            
            let newStringVal = "\(newLine) \(wrldArray.joined(separator: " "))"
            let rowNum = newData.count - 1
            
            if editString.count <= 10 {
                newData[(newData.count - 1)] = newLine
                continue
            }
            
            if editString.count <= 24 {
                totalRows = 1
            } else if editString.count <= 36 {
                totalRows = 2
            } else if editString.count <= 48 {
                totalRows = 3
            }else{
                totalRows = 4
            }
            
            if type == .extraLine || type == .largeLineOne {
                if totalRows == 1 || editString.count >= (totalRows * 12 + 6) {
                    totalRows += 1
                }
            }
            stringCount = self.totalcharacterCount(totalCount: newStringVal.count, totalRow: totalRows - rowNum)
            
            switch type {
            case .defaultTemp:
                break
            case .largeLineOne:
                if newData.count == 1 {
                    stringCount = Int(Double(stringCount) * 0.70)
                    stringCount = stringCount < 10 ? 10 : stringCount
                }
            case .extraLine:
               break
            case .singleLine:
                break
            }
            
            if newLine.count <= stringCount {
                newData[(newData.count - 1)] = newLine
            } else if newData.count == totalRows {
                newData[(newData.count - 1)] = newLine
            } else {
                newData.append(line)
            }
        }
        
        if isEditText {
            self.updateTemplate(stringArr: newData)
        }
        return newData
    }
    
    func updateTemplate(stringArr: [String]) {
        modifyPerson { (editModel) in
            var edit = editModel.editTemplateVMArr[editModel.selectedTemplateTag]
            edit.templateStringArra = stringArr
            edit.copyTemplateStringArra = stringArr
            editModel.editTemplateVMArr[editModel.selectedTemplateTag] = edit
            editModel.editTextVM = edit
            editModel.editTextVM.selectedSlickLabelSubTemp = .temp1
        }
    }
    
    func calculateWordForDefaultArray(str : String ) -> [String] {
        let editString = str.trimmingCharacters(in: .whitespacesAndNewlines)
        var newData = [String]()
        var wrldArray = editString.isEmpty ? editVM.defaultString.components(separatedBy: " ") : editString.components(separatedBy: " ")
        var stringCount = 0
        var totalRows = 5
        guard wrldArray.count > 1 else {
            newData = wrldArray
            totalRows = 1
            if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms{
                editVM.pictogramsText = "1"
                newData.insert(editVM.pictogramsText, at: totalRows/2)
            }
            return newData
        }
        
        while wrldArray.count > 0 {
            let intIndex  = 1
            
            let stringLine = wrldArray[0..<min(intIndex,wrldArray.count)]
            wrldArray.removeSubrange(0..<min(intIndex,wrldArray.count))
            let line = stringLine.first!.trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard newData.count > 0 else {
                newData.append(line)
                continue
            }
            let val = newData.last!
            let newLine = "\(val.trimmingCharacters(in: .whitespacesAndNewlines)) \(line)"
            
            let newStringVal = "\(newLine) \(wrldArray.joined(separator: " "))"
            let rowNum = newData.count - 1
            
            if editString.count <= 5 {
                newData[(newData.count - 1)] = newLine
                continue
            }
            
            editVM.pictogramsText = "C"
            if editString.count <= 15 {
                totalRows = 2
                editVM.pictogramsText = "n"
            } else if editString.count <= 30 {
                totalRows = 3
                editVM.pictogramsText = "k"
            } else if editString.count <= 45 {
                totalRows = 4
                editVM.pictogramsText = "Q"
            }
            
            stringCount = self.totalcharacterCount(totalCount: newStringVal.count, totalRow: totalRows - rowNum)
            if newLine.count <= stringCount {
                newData[(newData.count - 1)] = newLine
            } else if newData.count == totalRows {
                newData[(newData.count - 1)] = newLine
            } else {
                newData.append(line)
            }
        }
        if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id) == TemplateEnum.Pictograms{
//            editVM.pictogramsText = "\(totalRows)"
            newData.insert(editVM.pictogramsText, at: totalRows/2)
        }
        return newData
    }
    
    
    func UpdateTextUnderlineForCell(editModel: EditVM, titleLbl : UILabel, text : String) {
        
        if editModel.editTextVM.templateTextAsset.isTextUnderLine {
            var underlineAttribute : [NSAttributedString.Key : Any] = [:]
            if editModel.editTextVM.templateTextAsset.isStrikeThrough{
                underlineAttribute = [NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue,NSAttributedString.Key.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            } else {
                underlineAttribute = [NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue]
            }
            let text_String = text
            let underlineAttributedString = NSAttributedString(string: text_String, attributes: underlineAttribute)
            titleLbl.attributedText = underlineAttributedString
        } else if editModel.editTextVM.templateTextAsset.isStrikeThrough {
            var underlineAttribute : [NSAttributedString.Key : Any] = [:]
            if editModel.editTextVM.templateTextAsset.isTextUnderLine{
                underlineAttribute = [NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue,NSAttributedString.Key.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            } else {
                underlineAttribute = [NSAttributedString.Key.strikethroughStyle: NSUnderlineStyle.single.rawValue]
            }
            
            let text_String =  text
            let underlineAttributedString = NSAttributedString(string: text_String, attributes: underlineAttribute)
            titleLbl.attributedText = underlineAttributedString
        } else {
            let text_String = text
            let attributeString: NSMutableAttributedString =  NSMutableAttributedString(string: text_String)
            attributeString.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: NSMakeRange(0, attributeString.length))
            titleLbl.attributedText = attributeString
            
            titleLbl.text = text
        }
    }
    
    @objc func copyTemplate(sender:UIButton) {
        addGuestureToCopyTextView()
    }
    
    func addGuestureToCopyTextView() {
        let templetView = Bundle.main.loadNibNamed("TextTemplet", owner: nil, options: nil)?.first as! TextTemplet
        templetView.tag = editVM.editTemplateArr.isEmpty ? 0 : editVM.editTemplateArr.count
        
        
        templetView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        templetView.clipsToBounds = true
        templetView.tableView.register(UINib(nibName: "TextLabelCell", bundle: Bundle.main), forCellReuseIdentifier: "TextLabelCell")
        
//        templetView.frame.size.width = 200//editVM.isLargeWidth ? 250 : 150
        //        templetView.frame.size.height = 300
        
        let singleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.singleTapGesture(recognizer:)))
        singleTapGesture.numberOfTapsRequired = 1
        templetView.addGestureRecognizer(singleTapGesture)
        
        let doubleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(addAndUpdateText(sender:)))
        doubleTapGesture.numberOfTapsRequired = 2
        templetView.addGestureRecognizer(doubleTapGesture)
        
        singleTapGesture.require(toFail: doubleTapGesture)
        
        let pangesture : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(recognizer:)))
        pangesture.minimumNumberOfTouches = 1
        pangesture.maximumNumberOfTouches = 1
        templetView.addGestureRecognizer(pangesture)
        
        let pinchgesture : UIPinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(recognizer:)))
        pinchgesture.delegate = self
        templetView.addGestureRecognizer(pinchgesture)
        
        let rotationgesture : UIRotationGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(handleRotate(recognizer:)))
        rotationgesture.delegate = self
        templetView.addGestureRecognizer(rotationgesture)
        
        
        let pangestureForBtn : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(rotateViewPanGesture(_:)))
        templetView.dragBtn.addGestureRecognizer(pangestureForBtn)
        
        if let type = TemplateEnum(rawValue: editVM.editTextVM.id ?? 0){
            templetView.setQuotesState(type)
        }
        
        editView.addSubview(templetView)
        editView.isUserInteractionEnabled = true
        templetView.copyBtn.addTarget(self, action: #selector(copyTemplate(sender:)), for: .touchUpInside)
        templetView.crossBtn.addTarget(self, action: #selector(deleteTextTemplate), for: .touchUpInside)
        modifyPerson { (editModel) in
            editModel.editTextVM.selectedTemplateView.dottedView.deleteDrawing()
            editModel.editTextVM.selectedTemplateView.dragBtn.isHidden = true
            editModel.editTextVM.selectedTemplateView.copyBtn.isHidden = true
            editModel.editTextVM.selectedTemplateView.crossBtn.isHidden = true
            var edit = editModel.editTemplateVMArr[editModel.selectedTemplateTag]
            edit.selectedTemplateView = templetView
            edit.selectedTemplateView.origin = editModel.editTemplateVMArr[editVM.selectedTemplateTag].templateFrame.origin
            let scale = editModel.editTemplateVMArr[editModel.selectedTemplateTag].templateScaleVal
            //            let rotationAngle = editModel.editTemplateScaleArr[editModel.selectedTemplateTag]
            editModel.selectedTemplateTag = editModel.editTemplateArr.isEmpty ? 0 : editModel.editTemplateArr.count
            editModel.editTextVM = edit
            editModel.editTextVM.selectedTemplateView.dottedView.drawDottedBoarder()
            editModel.editTextVM.selectedTemplateView.dragBtn.isHidden = false
            editModel.editTextVM.selectedTemplateView.copyBtn.isHidden = false
            editModel.editTextVM.selectedTemplateView.crossBtn.isHidden = false
            if let id = editVM.editTextVM.id,let type = TemplateEnum(rawValue: id){
                editModel.editTextVM.selectedTemplateView.setQuotesState(type)
            }
            
            editModel.editTemplateArr.append(templetView)
            edit.templateFrame = edit.selectedTemplateView.frame
            edit.templateScaleVal = scale
            edit.templateRotationAngle = 0.0
            editModel.editTemplateVMArr.append(edit)
            templetView.tableView.delegate = self
            templetView.tableView.dataSource = self
        }
        
        delay(0.3) {
            UIView.animate(withDuration: 0.5) {
                let scale = self.editVM.editTemplateVMArr[self.editVM.selectedTemplateTag].templateScaleVal
                self.editVM.editTextVM.selectedTemplateView.transform = CGAffineTransform(scaleX: CGFloat(scale), y: CGFloat(scale))
                let rotationAngle = self.editVM.editTemplateVMArr[self.editVM.selectedTemplateTag].templateRotationAngle
                if rotationAngle != 0 {
                    self.editVM.editTextVM.selectedTemplateView.transform = CGAffineTransform(rotationAngle: rotationAngle)
                }
            }
        }
    }
    
    func updateReplaceTextView(index : Int, editModel : EditVM) {
        if editVM.editTemplateVMArr.isEmpty{return}
        let templetView = Bundle.main.loadNibNamed("TextTemplet", owner: nil, options: nil)?.first as! TextTemplet
        templetView.tag = editModel.editTextVM.selectedTemplateView.tag
        
//        templetView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        templetView.clipsToBounds = true
        templetView.tableView.register(UINib(nibName: "TextLabelCell", bundle: Bundle.main), forCellReuseIdentifier: "TextLabelCell")
        if let id = editVM.editTextVM.id,(TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate || TemplateEnum(rawValue: id) == TemplateEnum.harder || TemplateEnum(rawValue: id) == TemplateEnum.style){
            if let id = editVM.editTextVM.id,(TemplateEnum(rawValue: id) == TemplateEnum.multiLineTemplate){
                if let string = editModel.editTextVM.templateStringArra.first, let font = UIFont(name: SlickLabelSubTemplate.temp1.fontName, size: SlickLabelSubTemplate.temp1.fontSize){
                    let labelSize = string.getStringSizeForFont(font: font)
                    if (labelSize.width + CGFloat(54 + 30)) < editView.frame.size.width{
                        let val = (labelSize.width + CGFloat(84))
                        templetView.frame.size.width = (val)
                    }else{
                        templetView.frame.size.width = (editView.frame.size.width - 60)
                    }
                }else if  let string = editModel.editTextVM.defaultTemplateString.first, let font = UIFont(name: editModel.editTextVM.selectedSlickLabelSubTemp.fontName, size: editModel.editTextVM.selectedSlickLabelSubTemp.fontSize), editModel.editTextVM.templateStringArra.isEmpty{
                    let labelSize = string.getStringSizeForFont(font: font)
                    if (labelSize.width + CGFloat(54 + 30)) < editView.frame.size.width{
                        let val = (labelSize.width + CGFloat(84))
                        templetView.frame.size.width = (val)
                    }else{
                        templetView.frame.size.width = (editView.frame.size.width - 60)
                    }
                }
            }else{
                if let string = editModel.editTextVM.templateStringArra.first, let font = UIFont(name: editModel.editTextVM.defaultFont, size: SlickLabelSubTemplate.temp1.fontSize){
                    let labelSize = string.getStringSizeForFont(font: font)
                    if (labelSize.width + CGFloat(54 + 30)) < editView.frame.size.width{
                        let val = (labelSize.width + CGFloat(84))
                        templetView.frame.size.width = (val)
                    }else{
                        templetView.frame.size.width = (editView.frame.size.width - 60)
                    }
                }else if  let string = editModel.editTextVM.defaultTemplateString.first, let font = UIFont(name: editModel.editTextVM.defaultFont, size: editModel.editTextVM.selectedSlickLabelSubTemp.fontSize), editModel.editTextVM.templateStringArra.isEmpty{
                    let labelSize = string.getStringSizeForFont(font: font)
                    if (labelSize.width + CGFloat(54 + 30)) < editView.frame.size.width{
                        let val = (labelSize.width + CGFloat(84))
                        templetView.frame.size.width = (val)
                    }else{
                        templetView.frame.size.width = (editView.frame.size.width - 60)
                    }
                }
            }
        }else if let id = editVM.editTextVM.id,(TemplateEnum(rawValue: id) == TemplateEnum.stylish || TemplateEnum(rawValue: id) == TemplateEnum.storms_Coming){
            if let string = editModel.editTextVM.templateStringArra.first, let fontVal = UIFont(name: editModel.editTextVM.defaultFont, size: 22) {
                let labelSize = string.getStringSizeForFont(font: fontVal)
                
                if editModel.editTextVM.selectedStylishTemplate == .temp4 && (labelSize.width + CGFloat(54 + 30)) > editModel.editTextVM.selectedStylishTemplate.tempWidth{
                    templetView.frame.size.width = editModel.editTextVM.selectedStylishTemplate.tempWidth
                }else if (labelSize.width + CGFloat(54 + 30)) < editModel.editTextVM.selectedStylishTemplate.tempWidth, editModel.editTextVM.selectedStylishTemplate.tempWidth < editView.frame.size.width{
                    let val = (labelSize.width + CGFloat(84))
                    templetView.frame.size.width = (val)
                }else{
                    templetView.frame.size.width = (editView.frame.size.width - 40)
                }
            }else if let string = editModel.editTextVM.defaultTemplateString.first, let fontVal = UIFont(name: editModel.editTextVM.defaultFont, size: 22) {
                let labelSize = string.getStringSizeForFont(font: fontVal)
                
                if editModel.editTextVM.selectedStylishTemplate == .temp4 && (labelSize.width + CGFloat(54 + 30)) > editModel.editTextVM.selectedStylishTemplate.tempWidth{
                    templetView.frame.size.width = editModel.editTextVM.selectedStylishTemplate.tempWidth
                }else if (labelSize.width + CGFloat(54 + 30)) < editModel.editTextVM.selectedStylishTemplate.tempWidth, editModel.editTextVM.selectedStylishTemplate.tempWidth < editView.frame.size.width{
                    let val = (labelSize.width + CGFloat(84))
                    templetView.frame.size.width = (val)
                }else{
                    templetView.frame.size.width = (editView.frame.size.width - 40)
                }
            }
        }else if let id = editVM.editTextVM.id,(TemplateEnum(rawValue: id) == TemplateEnum.writeTemplate){
            if let string = editModel.editTextVM.templateStringArra.first, let fontVal = UIFont(name: editModel.editTextVM.defaultFont, size: 22) {
                let labelSize = string.getStringSizeForFont(font: fontVal)
                
                if (labelSize.width + CGFloat(54 + 30)) < 250, 250 < editView.frame.size.width{
                    let val = (labelSize.width + CGFloat(84))
                    templetView.frame.size.width = (val)
                }else{
                    templetView.frame.size.width = (editView.frame.size.width - 40)
                }
            }else if let string = editModel.editTextVM.defaultTemplateString.first, let fontVal = UIFont(name: editModel.editTextVM.defaultFont, size: 22) {
                let labelSize = string.getStringSizeForFont(font: fontVal)
                
                if (labelSize.width + CGFloat(54 + 30)) < 250, 250 < editView.frame.size.width{
                    let val = (labelSize.width + CGFloat(84))
                    templetView.frame.size.width = (val)
                }else{
                    templetView.frame.size.width = (editView.frame.size.width - 40)
                }
            }
        }
        
//        templetView.frame.size.width = 200
        //        templetView.frame.size.height = 300
        
        let singleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.singleTapGesture(recognizer:)))
        singleTapGesture.numberOfTapsRequired = 1
        templetView.addGestureRecognizer(singleTapGesture)
        
        let doubleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(addAndUpdateText(sender:)))
        doubleTapGesture.numberOfTapsRequired = 2
        templetView.addGestureRecognizer(doubleTapGesture)
        
        singleTapGesture.require(toFail: doubleTapGesture)
        
        let pangesture : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(recognizer:)))
        pangesture.minimumNumberOfTouches = 1
        pangesture.maximumNumberOfTouches = 1
        templetView.addGestureRecognizer(pangesture)
        
        let pinchgesture : UIPinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(recognizer:)))
        pinchgesture.delegate = self
        templetView.addGestureRecognizer(pinchgesture)
        
        let rotationgesture : UIRotationGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(handleRotate(recognizer:)))
        rotationgesture.delegate = self
        templetView.addGestureRecognizer(rotationgesture)
        
        let pangestureForBtn : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(rotateViewPanGesture(_:)))
        templetView.dragBtn.addGestureRecognizer(pangestureForBtn)
        
        if let id = editModel.editTextVM.id,let type = TemplateEnum(rawValue: id){
            templetView.setQuotesState(type)
        }
        
        editView.addSubview(templetView)
        editView.isUserInteractionEnabled = true
        templetView.copyBtn.addTarget(self, action: #selector(copyTemplate(sender:)), for: .touchUpInside)
        templetView.crossBtn.addTarget(self, action: #selector(deleteTextTemplate), for: .touchUpInside)
        
        var edit = editModel.editTemplateVMArr[index]
        edit.selectedTemplateView = templetView
        edit.selectedTemplateView.origin = editModel.editTemplateVMArr[index].templateFrame.origin
        let scale = editModel.editTemplateVMArr[index].templateScaleVal
        let rotationAngle = editModel.editTemplateVMArr[index].templateRotationAngle
        editVM.editTextVM = edit
        
        if let id = editModel.editTextVM.id,let type = TemplateEnum(rawValue: id){
            editVM.editTextVM.selectedTemplateView.setQuotesState(type)
        }
        editVM.editTextVM.isSlickLabelBlack = editModel.editTextVM.isSlickLabelBlack
        editVM.editTextVM.defaultTemplateString = editModel.editTextVM.defaultTemplateString
        editVM.editTextVM.didMoveFirstTime = editModel.editTextVM.didMoveFirstTime
        editVM.editTextVM.textColorOpacity = editModel.editTextVM.textColorOpacity
        editVM.editTextVM.selectedStylishTemplate = editModel.editTextVM.selectedStylishTemplate
        editVM.editTextVM.selectedDanielSubTemp = editModel.editTextVM.selectedDanielSubTemp
        editVM.editTextVM.selectedSlickLabelSubTemp = editModel.editTextVM.selectedSlickLabelSubTemp
        editVM.editTextVM.copyTemplateStringArra = editModel.editTextVM.copyTemplateStringArra
        editVM.editTextVM.templateStringArra = editModel.editTextVM.templateStringArra
        editVM.editTextVM.templateTextAlignment = editModel.editTextVM.templateTextAlignment
        editVM.editTextVM.selectedSubTemplate = editModel.editTextVM.selectedSubTemplate
        editVM.editTextVM.templateTextAsset = editModel.editTextVM.templateTextAsset
        editVM.editTextVM.defaultFont = editModel.editTextVM.defaultFont
        editVM.editTextVM.fontName = editModel.editTextVM.fontName
        editVM.editTemplateArr[index] = templetView
        editVM.editTextVM.templateScaleVal = scale
        editVM.editTextVM.templateRotationAngle = rotationAngle
        editVM.editTextVM.templateFrame = edit.selectedTemplateView.frame
        editVM.editTemplateVMArr[index] = editVM.editTextVM
        
        templetView.tableView.delegate = self
        templetView.tableView.dataSource = self
        templetView.tableView.reloadData {
            if self.editVM.editTemplateVMArr.indices.contains(index){
                self.editVM.editTextVM.selectedTemplateView.origin = self.editVM.editTemplateVMArr[index].templateFrame.origin
            }
            
            let scalev = CGAffineTransform(scaleX: CGFloat(scale), y: CGFloat(scale))
            if rotationAngle != 0{
                self.editVM.editTextVM.selectedTemplateView.transform = scalev.rotated(by: rotationAngle)
            } else {
                self.editVM.editTextVM.selectedTemplateView.transform = scalev
            }
            
            if editModel.isShapeSelected {
                self.editVM.editTextVM.selectedTemplateView.prepareForSelection(false)
            } else {
                self.editVM.editTextVM.selectedTemplateView.prepareForSelection(true)
            }
            
            if let id = self.editVM.editTextVM.id, let type = TemplateEnum(rawValue: id), (type == .simpleTextTemplate || type == .time_To_Shine || type == .fresh_Fruit_Juice || type == .wanted || type == .friends_Forever || type == .stranger), self.editVM.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.boarder.rawValue || self.editVM.editTextVM.selectedSubTemplate.subType() == SubTemplateForSimpleText.SubType.boarder_underLine.rawValue {
                self.editVM.editTextVM.selectedTemplateView.setBoarder(forTemp: true, boarderColor: .black)
            }else{
                self.editVM.editTextVM.selectedTemplateView.setBoarder(forTemp: false, boarderColor: .black)
            }
            
            delay(1.0) {
                NotificationCenter.default.post(name: .updateTemplateForEdit, object: nil)
            }
        }
        
    }
    
    @objc func deleteTextTemplate() {
        modifyPerson { (editModel) in
            editModel.editTemplateArr.remove(at: editModel.selectedTemplateTag)
            editModel.editTemplateVMArr.remove(at: editModel.selectedTemplateTag)
            
            if editModel.selectedTemplateTag > 0 {
                editModel.selectedTemplateTag = editModel.editTemplateVMArr.count - 1
                editModel.editTextVM = editModel.editTemplateVMArr[editModel.selectedTemplateTag]
            } else {
                editModel.selectedTemplateTag = 0
                if editModel.editTemplateVMArr.indices.contains(editModel.selectedTemplateTag) {
                    editModel.editTextVM = editModel.editTemplateVMArr[editModel.selectedTemplateTag]
                }
            }
        }
    }
    
    func removeBoarderFromTemplate(temp : TextTemplet) {
        if temp.dottedView != nil {
            temp.dottedView.deleteDrawing()
            temp.dragBtn.isHidden = true
            temp.copyBtn.isHidden = true
            temp.crossBtn.isHidden = true
        }
    }
    
    func addBoarderToTemplate(temp : TextTemplet) {
        if temp.dottedView != nil {
            temp.dottedView.drawDottedBoarder()
            temp.dragBtn.isHidden = false
            temp.copyBtn.isHidden = false
            temp.crossBtn.isHidden = false
        }
    }
}

extension EditVC : UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}

extension UILabel {
    var actualFontSize: (CGFloat, CGSize) {
        var fontSize: CGFloat = 1.0
        var size = self.text?.getStringSizeForFont(font: self.font.withSize(fontSize))
        while size!.width < self.frame.width {
            fontSize += 1.0
            size = self.text?.getStringSizeForFont(font: self.font.withSize(fontSize))
        }
        
        
        //initial label
//        let fullSizeLabel = UILabel(frame: self.frame)
//        fullSizeLabel.font = self.font
//        fullSizeLabel.text = self.text
//        fullSizeLabel.adjustsFontSizeToFitWidth = true
//        fullSizeLabel.minimumScaleFactor = 0.1
//        fullSizeLabel.sizeToFit()
//
//        var actualFontSize: CGFloat = self.font.pointSize * (self.bounds.size.width / fullSizeLabel.bounds.size.width);
//
//        //correct, if new font size bigger than initial
//        actualFontSize = actualFontSize < self.font.pointSize ? actualFontSize : self.font.pointSize;
        
        return (fontSize, size ?? .zero)
    }
}

extension UITableView {
    func reloadData(completion:@escaping ()->()) {
        UIView.animate(withDuration: 0, animations: { self.reloadData() })
        { _ in completion() }
    }
}

extension CGAffineTransform {
    var scaleValue: Double {
        return sqrt(Double(a * a + c * c))
    }
}

func getRotateAngle(myView : UIView) -> CGFloat {
    let radians = atan2(myView.transform.b, myView.transform.a)
    var degrees = radians * 180 / .pi
    degrees.round()
    let realDegrees = degrees >= 0 ? abs(degrees) : 360 + degrees
    print("Degrees:: \(realDegrees)")
    return realDegrees
}

func getStringFromImage(name: String) -> NSMutableAttributedString{
    let attachment = NSTextAttachment()
    attachment.image = UIImage(named: name)
    let attachmentString = NSAttributedString(attachment: attachment)
    let myString = NSMutableAttributedString(string: "")
    myString.append(attachmentString)
    return myString
}
