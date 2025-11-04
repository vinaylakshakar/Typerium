//
//  EditVC+ColorImageSelection.swift
//  Typerium
//
//  Created by Admin on 24/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension EditVC : LayoutSelectionVCProtocol , EditCategoryVCProtocol{
    
    func getSelectedAsset(editSectionType: EditSelectionType, colorHex: String?, image: UIImage?,editCategory : EditCategory) {
        
        if editSectionType == .Color {
            if let colorHex = colorHex{
                if editCategory == .Background{
                    modifyPerson { (editModel) in
                        editEffectType = .Color
                        editView.image = UIImage()
                        editView.backgroundColor = UIColor(hexString: colorHex)
                        editModel.backgroundColorOpacity.color = UIColor(hexString: colorHex)
                        hideShowColorCategoryOption(constant: 84, isHidden: false, color: UIColor(hexString: colorHex))
                        editModel.isBackgroundSetToColor = true
                    }
                }else if editCategory == .Text{
                    if editVM.editTemplateVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editEffectType = .Color
                        editModel.editTextVM.isTextGradientColor = false
                        editModel.editTextVM.textColorOpacity.color = UIColor(hexString: colorHex)
                        editModel.editTextVM.textGradientColor.startColor = UIColor(hexString: colorHex)
                        hideShowColorCategoryOption(constant: 84, isHidden: false, color: UIColor(hexString: colorHex))
                        
                        // Update for multiple template
                        editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
                    }
                    effectCollectionView.reloadData()
                }else if editCategory == .Shapes{
                    if editVM.editShapesVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editEffectType = .Color
                        editModel.editShapeVM.shapesColorOpacity.color = UIColor(hexString: colorHex)
                        editModel.editShapeVM.shapesGradientColor.startColor = UIColor(hexString: colorHex)
                        editModel.editShapeVM.isShapeGradientColor = false
                        hideShowColorCategoryOption(constant: 84, isHidden: false, color: UIColor(hexString: colorHex))
                        editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
                    }
//                    editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
                }
            }
        }else if editSectionType == .Shadow{
            if let colorHex = colorHex{
                if editCategory == .Text{
                    if editVM.editTemplateVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editTextVM.textShadowColorOpacity.color =  UIColor(hexString: colorHex)
                        editModel.editTextVM.textShadowBlur.color =  UIColor(hexString: colorHex)
                        
                        // Update for multiple template
                        editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
                        effectCollectionView.reloadData()
                    }
                }
                else if editCategory == .Shapes{
                    if editVM.editShapesVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editShapeVM.shapesShadowBlur.color = UIColor(hexString: colorHex)
                        editModel.editShapeVM.shapesShadowColorOpacity.color = UIColor(hexString: colorHex)
                        
                        editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
                    }
//                    editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
                    effectCollectionView.reloadData()
                }
            }
        } else if editSectionType == .gradientStartColor{
            
            if let colorHex = colorHex{
                if editCategory == .Text{
                    if editVM.editTemplateVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editTextVM.isTextGradientColor = true
                        editModel.editTextVM.textGradientColor.startColor = UIColor(hexString: colorHex)
                        // Update for multiple template
                        editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
                        
                    }
                }else if editCategory == .Shapes{
                    if editVM.editShapesVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editShapeVM.shapesGradientColor.startColor = UIColor(hexString: colorHex)
                        editModel.editShapeVM.isShapeGradientColor = true
                        
                        editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
                    }
//                    editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
                    effectCollectionView.reloadData()
                }
            }
        }else if editSectionType == .gradientEndColor{
            if let colorHex = colorHex{
                if editCategory == .Text{
                    if editVM.editTemplateVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editTextVM.isTextGradientColor = true
                        editModel.editTextVM.textGradientColor.endColor = UIColor(hexString: colorHex)
                        // Update for multiple template
                        editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
                        
                    }
                }else if editCategory == .Shapes{
                    if editVM.editShapesVMArr.isEmpty{return}
                    modifyPerson { (editModel) in
                        editModel.editShapeVM.shapesGradientColor.endColor = UIColor(hexString: colorHex)
                        editModel.editShapeVM.isShapeGradientColor = true
                        
                        editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
                    }
//                    editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
                    effectCollectionView.reloadData()
                }
            }
        }else{
            modifyPerson { (editModel) in
                editView.image = image
                editModel.isBackgroundSetToColor = false
                editModel.backgroundImage = image ?? UIImage()
                if editModel.id != nil {
                    editModel.isBackgroundImageUpdated = true
                }
            }
        }
    }
    
    func setBackgroundForUndoRedo(editModel : EditVM) {
        if editModel.isBackgroundSetToColor {
            self.editView.image = UIImage()
            self.editView.backgroundColor = editModel.backgroundColorOpacity.color.withAlphaComponent(editModel.backgroundColorOpacity.opacityVal)
        } else {
            self.editView.image = editModel.backgroundImage
        }
    }
}
