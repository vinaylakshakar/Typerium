//
//  EditVM.swift
//  Typerium
//
//  Created by Admin on 20/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

struct EditVM {
    var id: String? = nil
    var editTemplateArr = [TextTemplet]()
    var editTemplateVMArr = [EditTextVM]()
    var selectedTemplateTag : Int = 0
    var pictogramsText = "1"
//    var editTemplateFrameArr = [CGRect]()
//    var editTemplateScaleArr = [CGFloat]()
//    var editTemplateRotationAngleArr = [CGFloat]()
    
    var editShapesArr = [ShapeTemplateView]()
    var editShapesVMArr = [EditShapeVM]()
    var selectedShapeTag : Int = 0
    
    var isBackgroundImageUpdated : Bool = false
    var isEffectImageUpdated : Bool = false
    var isShapeSelected : Bool = false
    var isLargeWidth = true
    
    var defaultHue: Float = 205 //default color of blue truck
    var hueRange: Float = 60 //hue angle that we want to replace
    var ciImageForColorise: CIImage?
    
    var effectsView = UIImageView()
    var effectID : String = "0"
    
    var backgroundImage = UIImage()
    var isBackgroundSetToColor = true
    
    var defaultString: String = "Double Tap To Edit Text"
    
    var backgroundColorOpacity: (color: UIColor, opacityVal: CGFloat) = (color: .white, opacityVal: 1.0)
    var effectAdjustment: (bringhtness: Float, contrast: Float, saturation: Float, colorise: Float) = (bringhtness: 0, contrast: 2, saturation: 0, colorise: 0.5)
    var isEffectAdjustmentUpdated : (bringhtness: Bool, contrast: Bool, saturation: Bool, colorise: Bool) = (bringhtness: false, contrast: false, saturation: false, colorise: false)
    
    var editTextVM = EditTextVM()
    var editShapeVM = EditShapeVM()
    
    //Scaling Values
    var scaleFactor: CGFloat = 1
    
    // below from this line is work for undo manager.. Please do not write any other funtionality code below this line.. only undo and redo logic will be written below this.
    
    struct Diff {
        let from: EditVM
        let to: EditVM
        
        fileprivate init(from: EditVM, to: EditVM) {
            self.from = from
            self.to = to
        }
        
        var hasChanges: Bool {
            return from != to
        }
    }
    
    func diffed(with other: EditVM) -> Diff {
        return Diff(from: self, to: other)
    }
}

// MARK: - Equatable
extension EditVM: Equatable {
    static func ==(_ firstModel: EditVM, _ secondModel: EditVM) -> Bool {
        return firstModel.backgroundColorOpacity.color == secondModel.backgroundColorOpacity.color &&
            firstModel.backgroundImage == secondModel.backgroundImage &&
            firstModel.isBackgroundSetToColor == secondModel.isBackgroundSetToColor &&
            firstModel.effectsView == secondModel.effectsView &&
            firstModel.backgroundColorOpacity == secondModel.backgroundColorOpacity &&
            firstModel.effectAdjustment.contrast == secondModel.effectAdjustment.contrast &&
            firstModel.effectAdjustment.bringhtness == secondModel.effectAdjustment.bringhtness &&
            firstModel.effectAdjustment.saturation == secondModel.effectAdjustment.saturation &&
            firstModel.isEffectAdjustmentUpdated == secondModel.isEffectAdjustmentUpdated &&
            firstModel.effectAdjustment.colorise == secondModel.effectAdjustment.colorise &&
            firstModel.editTextVM == secondModel.editTextVM &&
            firstModel.editShapeVM == secondModel.editShapeVM &&
            firstModel.editTemplateVMArr == secondModel.editTemplateVMArr &&
            firstModel.selectedTemplateTag == secondModel.selectedTemplateTag &&
            firstModel.editTemplateArr == secondModel.editTemplateArr &&
            firstModel.editShapesVMArr == secondModel.editShapesVMArr &&
            firstModel.selectedShapeTag == secondModel.selectedShapeTag &&
            firstModel.isShapeSelected == secondModel.isShapeSelected
    }
}

// MARK: - Model to VM Mapping
extension EditVC {
    func prepareEditVM(editInfoModel: EditInfoModel, id: String?) -> EditVM {
        var editVM = EditVM()
        editVM.id = id
        
        for (index,shapeInfo) in editInfoModel.shapes.enumerated() {
            var editShapeVM = EditShapeVM()
            editShapeVM.imageId = shapeInfo.id
            editShapeVM.isShapeGradientColor = shapeInfo.isGColor
            editShapeVM.shadowGradientColorDirectionSlider = Float(shapeInfo.gDirection)
            editShapeVM.shapesShadowColorOpacity = shapeInfo.shadowColor.getColorObj()
            editShapeVM.shapesShadowBlur = shapeInfo.shadowBlur.getBlurObj()
            editShapeVM.shapesGradientColor = shapeInfo.gColor.getGradientObj()
            
            editShapeVM.shapesView = self.createShape(scaleVal: CGFloat(shapeInfo.scale), rotation: CGFloat(shapeInfo.rotation), frame: shapeInfo.frame.getRect(), index: index)
            
            editShapeVM.shapeFrame = shapeInfo.frame.getRect()
            editShapeVM.shapeScaleVal = CGFloat(shapeInfo.scale)
            editShapeVM.shapeRotationAngle = CGFloat(shapeInfo.rotation)
            editVM.editShapesVMArr.append(editShapeVM)
            editVM.editShapesArr.append(editShapeVM.shapesView)
            editVM.editShapeVM = editShapeVM
            
            editVM.getImageInfo(imageId: editShapeVM.imageId ?? 0) {[weak self] (json) in
                guard self != nil else { return }

                let imageUrl = json["data"]["image_url"].stringValue
                let imgId = json["data"]["id"].intValue
                let url = URL(string: imageUrl)

                if !imageUrl.isEmpty {
                    DispatchQueue.global().async {
                        guard let data = try? Data(contentsOf: url!) else {
                            return
                        }

                        DispatchQueue.main.async {
                            if let index = editVM.editShapesVMArr.firstIndex(where: { $0.shapesView.shapeImage.image == nil && $0.imageId == imgId }) {
                                let editShapeVM = editVM.editShapesVMArr[index]
                                editShapeVM.shapesView.shapeImage.image = UIImage(data: data)!
                                editVM.editShapesVMArr[index] = editShapeVM
                                
                                editVM.editShapesArr[index] = editShapeVM.shapesView
                                editVM.selectedShapeTag =  index
                                editVM.editShapeVM = editShapeVM
                                self?.addUpdateShapesObject(editModel: editVM)
                                self?.updateShapesAssetForUndoAndRedo(editModel: editVM)
                            }
                        }
                    }
                }
            }
        }
        
        for (index,templateInfo) in editInfoModel.templates.enumerated() {
            var editTextVM = EditTextVM()
            editTextVM.id = templateInfo.id
            editTextVM.templateStringArra = templateInfo.strArr
            editTextVM.isTextGradientColor = templateInfo.isGColor
            editTextVM.textGradientColorDirectionSlider = Float(templateInfo.gDirection)
            editTextVM.textColorOpacity = templateInfo.color.getColorObj()
            editTextVM.textShadowColorOpacity = templateInfo.shadowColor.getColorObj()
            editTextVM.textShadowBlur = templateInfo.shadowBlur.getBlurObj()
            editTextVM.textGradientColor = templateInfo.gColor.getGradientObj()
            editTextVM.templateTextAsset = templateInfo.getTextAssets()
            editTextVM.templateTextAlignment = templateInfo.getAlignmentObj()
            editTextVM.fontName = templateInfo.fontName
            editTextVM.defaultFont = templateInfo.fontName
            
            editTextVM.selectedTemplateView = self.createTemplate(scaleVal: CGFloat(templateInfo.scale), rotation: CGFloat(templateInfo.rotation), frame: templateInfo.frame.getRect(), index: index)
            
            editTextVM.templateFrame = templateInfo.frame.getRect()
            editTextVM.templateScaleVal = CGFloat(templateInfo.scale)
            editTextVM.templateRotationAngle = CGFloat(templateInfo.rotation)
            editTextVM.selectedDanielSubTemp = subTempForDaniel(rawValue: templateInfo.danielSubTemp) ?? .defaultTemp
            editTextVM.selectedStylishTemplate = SubTempForStylish(rawValue: templateInfo.stylishSubTemp) ?? .temp1
            editTextVM.selectedSlickLabelSubTemp = SlickLabelSubTemplate(rawValue: templateInfo.labelSubTemp) ?? .temp1
            editTextVM.isSlickLabelBlack = templateInfo.isLabelBgBlack
            
            editVM.editTemplateVMArr.append(editTextVM)
            editVM.editTemplateArr.append(editTextVM.selectedTemplateView)
        }
        
        editVM.isBackgroundSetToColor = editInfoModel.isBgColorSelected
        if !editVM.isBackgroundSetToColor {
            DispatchQueue.global().async {
                if let url = URL(string: editInfoModel.bgImgURL), let data = try? Data(contentsOf: url){
                    if let img = UIImage(data: data) {
                        DispatchQueue.main.async {
                            editVM.backgroundImage = img
                            let image = ["image" : img]
                            NotificationCenter.default.post(name: .setBackgroundImage, object: image)
                            if editInfoModel.bgImgURL.contains("file:///"){
                                Utils.deleteTempFile(urlString: editInfoModel.bgImgURL)
                            }
                        }
                    }
                }
            }
        }
        editVM.effectID = "\(editInfoModel.effectId)"
        editVM.backgroundColorOpacity = editInfoModel.bgColor.getColorObj()
        editVM.effectAdjustment = editInfoModel.effectInfo.getEffectObj()
        
        return editVM
    }
    
    func createTemplate(scaleVal: CGFloat, rotation: CGFloat, frame: CGRect, index : Int) -> TextTemplet {
        let templetView = Bundle.main.loadNibNamed("TextTemplet", owner: nil, options: nil)?.first as! TextTemplet
        templetView.tag = index
        
        templetView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        templetView.clipsToBounds = true
        templetView.tableView.register(UINib(nibName: "TextLabelCell", bundle: Bundle.main), forCellReuseIdentifier: "TextLabelCell")
        
        templetView.frame.size.width = 200
        //        templetView.frame.size.height = 300
        
        let tapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(addAndUpdateText(sender:)))
        tapGesture.numberOfTapsRequired = 2
        templetView.addGestureRecognizer(tapGesture)
        templetView.addGestureRecognizer(tapGesture)
        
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
        
        
        let singleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.singleTapGesture(recognizer:)))
        singleTapGesture.numberOfTapsRequired = 1
        templetView.addGestureRecognizer(singleTapGesture)
        
        templetView.tableView.reloadData {
            templetView.frame.origin = frame.origin
        }
        
        return templetView
    }
    
    func createShape(scaleVal: CGFloat, rotation: CGFloat, frame: CGRect, index: Int) -> ShapeTemplateView {
        let shapeImage = Bundle.main.loadNibNamed("ShapeTemplateView", owner: nil, options: nil)?.first as! ShapeTemplateView
        shapeImage.shapeImage.UIImageViewShadow(opacity: 1, shadowColor: .white, shadowBlurRadius: 1)
        shapeImage.tintColor = .white
        shapeImage.tag = index
        
        shapeImage.isUserInteractionEnabled = true
        let pangestureShape : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePanForShape(recognizer:)))
        pangestureShape.minimumNumberOfTouches = 1
        pangestureShape.maximumNumberOfTouches = 1
        shapeImage.addGestureRecognizer(pangestureShape)
        
        let pinchgestureShape : UIPinchGestureRecognizer = UIPinchGestureRecognizer(target: self, action: #selector(handlePinchForShape(recognizer:)))
        shapeImage.addGestureRecognizer(pinchgestureShape)
        
        let rotationgestureShape : UIRotationGestureRecognizer = UIRotationGestureRecognizer(target: self, action: #selector(handleRotateForShape(recognizer:)))
        shapeImage.addGestureRecognizer(rotationgestureShape)
        
        let pangestureForBtn : UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(rotateShapeViewPanGesture(_:)))
        shapeImage.dragBtn.addGestureRecognizer(pangestureForBtn)
        
        shapeImage.copyBtn.addTarget(self, action: #selector(copyShape), for: .touchUpInside)
        shapeImage.crossBtn.addTarget(self, action: #selector(deleteShapeTemplate), for: .touchUpInside)
        
        let singleTapGesture : UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.singleShapeTapGesture(recognizer:)))
        singleTapGesture.numberOfTapsRequired = 1
        shapeImage.addGestureRecognizer(singleTapGesture)
        
        shapeImage.frame = frame
        
        return shapeImage
    }
    
    func createEffects(image : UIImage) -> UIImageView {
        let effectImage = UIImageView(image: image)
        effectImage.contentMode = .scaleAspectFit
        effectImage.tag = usedEffectTag
        effectImage.frame = editView.bounds
        editView.addSubview(effectImage)//insertSubview(shapeImage, at: 3)
        
        let aUIImage = effectImage.image;
        let aCGImage = aUIImage?.cgImage;
        if let aaCGImage = aCGImage{
            aCIImage = CIImage(cgImage: aaCGImage)
            aCIImageForColorise = CIImage(cgImage: aaCGImage)
            let openGLContext = EAGLContext(api: .openGLES3)!
            context = CIContext(eaglContext: openGLContext)
            
            contrastFilter = CIFilter(name: "CIColorControls");
            contrastFilter.setValue(aCIImage, forKey: "inputImage")
            contrastFilter.setDefaults()
            
            
            contrastFilter = CIFilter(name: "CIColorControls");
            contrastFilter.setValue(aCIImage, forKey: "inputImage")
            contrastFilter.setDefaults()
            
            
            contrastFilter = CIFilter(name: "CIColorControls");
            contrastFilter.setValue(aCIImage, forKey: "inputImage")
            contrastFilter.setDefaults()
            
            let brightnessValue = self.contrastFilter.value(forKey: kCIInputBrightnessKey) as? Float
            let contrastValue = self.contrastFilter.value(forKey: kCIInputContrastKey) as? Float
            let saturationValue = self.contrastFilter.value(forKey: kCIInputSaturationKey) as? Float
            print((brightnessValue, contrastValue, saturationValue));
            
            editVM.effectAdjustment.bringhtness = brightnessValue ?? 0
            editVM.effectAdjustment.contrast = contrastValue ?? 0
            editVM.effectAdjustment.saturation = saturationValue ?? 0
        }
        return effectImage
    }
}


extension EditVM {
    func getImageInfo(imageId: Int, success: @escaping SuccessResponse) {
        WebServices.getDataUsingStringUrl(parameters: [:], endPoint: "\(baseUrl)\(WebServices.EndPoint.image)/\(imageId)", success: { (json) in
            success(json)
        }) { (error) -> (Void) in
            _APP_ALERT.popAlert(message: error.localizedDescription, messageType: .error)
        }
    }
}
