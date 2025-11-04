//
//  EditVC+ShapesTemplate.swift
//  Typerium
//
//  Created by Admin on 22/07/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

//MARK: - ADD SHAPES -
extension EditVC: ShapesVCDelegate {
    func getSelectedShapes(img: UIImage, is_premium: Bool, imageId: Int) {
        if is_premium && !_APP_MANAGER.isSubscriptionActive{
            let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
            _APP_DELEGATE.window?.rootViewController?.present(pro, animated: true, completion: nil)
        } else {
            addShape(img: img, imageId: imageId)
        }
    }
    
    //MARK:- Add shapes -
    func addShape(img: UIImage, imageId: Int) {
        if !editVM.editShapesVMArr.isEmpty { return }
        
        let shapeImage = Bundle.main.loadNibNamed("ShapeTemplateView", owner: nil, options: nil)?.first as! ShapeTemplateView
        shapeImage.tag = editVM.editShapesVMArr.isEmpty ? 0 : editVM.editShapesVMArr.count
        shapeImage.shapeImage.image = img
        shapeImage.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        shapeImage.clipsToBounds = true
        shapeImage.dottedView.drawDottedBoarder()
        
        shapeImage.shapeImage.UIImageViewShadow(opacity: 1, shadowColor: .white, shadowBlurRadius: 1)
        shapeImage.tintColor = .white
        
        editView.addSubview(shapeImage) //insertSubview(shapeImage, at: 1)
        shapeImage.isUserInteractionEnabled = true
        editView.isUserInteractionEnabled = true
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
        
        modifyPerson { (editModel) in
            var edit = EditShapeVM()
            edit.imageId = imageId
            edit.shapesView = shapeImage
            editModel.selectedShapeTag = editVM.editShapesVMArr.isEmpty ? 0 : editVM.editShapesVMArr.count
            edit.shapeFrame = edit.shapesView.frame
            edit.shapeScaleVal = 1
            edit.shapeRotationAngle = .zero
            edit.shapesView.prepareForSelection(true)
            
            editModel.editShapeVM = edit
            editModel.editShapesArr.append(shapeImage)
            editModel.editShapesVMArr.append(edit)
        }
    }
    
    //MARK:- Copy Shapes -
    @objc func copyShape() {
        let shapeImage = Bundle.main.loadNibNamed("ShapeTemplateView", owner: nil, options: nil)?.first as! ShapeTemplateView
        shapeImage.shapeImage.UIImageViewShadow(opacity: 1, shadowColor: .white, shadowBlurRadius: 1)
        shapeImage.tintColor = .white
        shapeImage.tag = editVM.editShapesVMArr.isEmpty ? 0 : editVM.editShapesVMArr.count
        shapeImage.shapeImage.image = editVM.editShapesVMArr[editVM.selectedShapeTag].shapesView.shapeImage.image
        
        editView.addSubview(shapeImage)
        shapeImage.isUserInteractionEnabled = true
        editView.isUserInteractionEnabled = true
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
        
        editVM.editShapeVM.shapesView.prepareForSelection(false)
        
        var editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
        editShapeVM.shapesView = shapeImage
        editShapeVM.shapesView.frame.origin = editVM.editShapeVM.shapeFrame.origin
        let scale = editShapeVM.shapeScaleVal
        let rotationAngle = editShapeVM.shapeRotationAngle
        let scalev = CGAffineTransform(scaleX: CGFloat(scale), y: CGFloat(scale))
        
        editShapeVM.shapesView.prepareForSelection(true)
        
        modifyPerson { (editVM) in
            editVM.selectedShapeTag = editShapeVM.shapesView.tag
            editVM.editShapesArr.append(shapeImage)
            editVM.editShapesVMArr.append(editShapeVM)
            editVM.editShapeVM = editShapeVM
        }
        
        if rotationAngle != 0 {
            editVM.editShapeVM.shapesView.transform = scalev.rotated(by: rotationAngle)
        } else {
            editVM.editShapeVM.shapesView.transform = scalev
        }
    }
    
    func addAndUpdateShape(index : Int, editModel : EditVM)  {
        if editVM.editShapesVMArr.isEmpty{return}
        var edit = editModel.editShapesVMArr[index]
        let shapeImage = edit.shapesView
        editView.addSubview(shapeImage)
        shapeImage.isUserInteractionEnabled = true
        editView.isUserInteractionEnabled = true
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
        
        edit.shapesView = shapeImage
        editVM.editShapeVM = edit
        if editModel.isShapeSelected {
            edit.shapesView.prepareForSelection(true)
        } else {
            edit.shapesView.prepareForSelection(false)
        }
    }
    
    //MARK:- Handle guesture -
    @objc func handlePanForShape(recognizer: UIPanGestureRecognizer) {
//        let translation = recognizer.translation(in: view)
//        if let view = recognizer.view {
//            view.center = CGPoint(x:view.center.x + translation.x,
//                                  y:view.center.y + translation.y)
//            editVM.editShapesVMArr[editVM.selectedShapeTag].shapeFrame = view.frame
//            selectUnselectShapes(view: view)
//
//            if recognizer.state == .ended{
//                print(view.frame)
//            }
//        }
        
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
        editVM.editShapesVMArr[editVM.selectedShapeTag].shapeFrame = gestureView.frame
        selectUnselectShapes(view: gestureView)
        
        recognizer.setTranslation(CGPoint.zero, in: view)
    }
    
    @objc func handlePinchForShape(recognizer: UIPinchGestureRecognizer) {
        if let view = recognizer.view {
            let pinchScale: CGFloat = recognizer.scale
            view.transform = view.transform.scaledBy(x: pinchScale, y: pinchScale)
            
            let maxWidth = editVM.editShapeVM.shapesView.originalFrame.width * 1.5
            
            if (maxWidth < view.frame.size.width){
                view.transform = .identity
                let previousScaleVal = editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal
                view.transform = view.transform.scaledBy(x: previousScaleVal, y: previousScaleVal)
                recognizer.scale = 1.0
                return
            }
            
            recognizer.scale = 1.0
            editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal = CGFloat(view.transform.scaleValue)
        }
    }
    
    @objc func handleRotateForShape(recognizer: UIRotationGestureRecognizer) {
        if let view = recognizer.view {
            let rotation: CGFloat = recognizer.rotation
            view.transform = view.transform.rotated(by: rotation)
            recognizer.rotation = 0.0
            
            editVM.editShapesVMArr[editVM.selectedShapeTag].shapeRotationAngle = rotation
        }
    }
    
    //MARK:- Single Shape TapGesture -
    @objc func singleShapeTapGesture(recognizer: UITapGestureRecognizer) {
        if let view = recognizer.view as? ShapeTemplateView{
            selectUnselectShapes(view: view)
        }
    }
    
    func selectUnselectShapes(view : UIView) {
        modifyPerson { (editModel) in
            if let index = editModel.editShapesArr.firstIndex(where: {$0.tag == view.tag}){
                editModel.selectedShapeTag = index
            }
            editModel.isShapeSelected = true
            editModel.editShapeVM.shapesView.prepareForSelection(false)
            
            editModel.editShapeVM = editVM.editShapesVMArr[editModel.selectedShapeTag]
            editModel.editShapeVM.shapesView = editVM.editShapesArr[editModel.selectedShapeTag]
            editModel.editShapeVM.shapesView.prepareForSelection(true)
        }
        
        self.effectCollectionView.reloadData()
    }
    
    //MARK:- Rotate and Scale shape using pan guesture-
    @objc func rotateShapeViewPanGesture(_ recognizer: UIPanGestureRecognizer) {
        let viewTemplateType = editVM.editShapeVM.shapesView
        touchLocation = recognizer.location(in: self.editView)
        let center = CalculateFunctions.CGRectGetCenter(viewTemplateType.frame)
        
        switch recognizer.state {
        case .began:
            deltaAngle = atan2(touchLocation!.y - center.y, touchLocation!.x - center.x) - CalculateFunctions.CGAffineTrasformGetAngle(viewTemplateType.transform)
            initialBounds = viewTemplateType.bounds
            initialDistance = CalculateFunctions.CGpointGetDistance(center, point2: touchLocation!)
            currentScale = Double(editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal)
            
        case .changed:
            let scale = sqrtf(Float(CalculateFunctions.CGpointGetDistance(center, point2: touchLocation!)) / Float(initialDistance!))
            let updatedScale = (currentScale ?? 1) + (Double(scale) - 1.0)
            let ang = atan2(touchLocation!.y - center.y, touchLocation!.x - center.x)
            let angleDiff = deltaAngle! - ang
            
//            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 1, options: .curveEaseOut, animations:{
                let scalev = CGAffineTransform(scaleX: CGFloat(updatedScale), y: CGFloat(updatedScale))
                viewTemplateType.transform =  scalev//.rotated(by: -angleDiff)
                viewTemplateType.layoutIfNeeded()
//            })
            
            viewTemplateType.setNeedsDisplay()
            
            let maxWidth = editVM.editShapeVM.shapesView.originalFrame.width * 1.5
            if (maxWidth < viewTemplateType.frame.size.width){
                viewTemplateType.transform = .identity
                let previousScaleVal = editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal
                let scalev = CGAffineTransform(scaleX: CGFloat(previousScaleVal), y: CGFloat(previousScaleVal))
                viewTemplateType.transform = scalev//.rotated(by: -angleDiff)
                //editVM.editShapesVMArr[editVM.selectedShapeTag].shapeRotationAngle = (-angleDiff)
                return
            }
            
            editVM.editShapeVM.shapesView = viewTemplateType
            editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal = CGFloat(updatedScale)
           // editVM.editShapesVMArr[editVM.selectedShapeTag].shapeRotationAngle = CGFloat(-angleDiff)
        case .ended:
            modifyPerson { (editModel) in
                editModel.editShapeVM.shapesView = viewTemplateType
                
                viewTemplateType.transform = viewTemplateType.transform.rotated(by: 0)
                
                editModel.editShapesVMArr[editVM.selectedShapeTag].shapeFrame = viewTemplateType.frame
                editModel.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal = editVM.editShapesVMArr[editVM.selectedShapeTag].shapeScaleVal
                //editModel.editShapesVMArr[editVM.selectedShapeTag].shapeRotationAngle = editVM.editShapesVMArr[editVM.selectedShapeTag].shapeRotationAngle
            }
            
            editVM.editShapeVM.shapesView.layoutIfNeeded()
        default:
            break
        }
    }
    
    //MARK:- Update shapes assets -
    func addUpdateShapesObject(editModel : EditVM) {
        for view in editView.subviews {
            if let shape = view as? ShapeTemplateView, shape.dottedView != nil {
                shape.prepareForSelection(false)
            }
            if view.tag == editModel.editShapeVM.shapesView.tag, let shape = view as? ShapeTemplateView{
                shape.removeFromSuperview()
            }else if !editModel.editShapesArr.contains(where: {$0.tag == view.tag}), view.isKind(of: ShapeTemplateView.self){
                view.removeFromSuperview()
            }else if editModel.editShapesArr.contains(where: {$0.tag == view.tag}), view.isKind(of: ShapeTemplateView.self){
                if let shape = view as? ShapeTemplateView {
                    if let index = editModel.editShapesArr.firstIndex(where: {$0.tag == view.tag}){
                        editVM.editShapesArr[index] = shape
                    }
                }
            }
        }
        
        if !editModel.editShapesArr.indices.contains(editModel.selectedShapeTag) { return }
        addAndUpdateShape(index: editModel.selectedShapeTag, editModel: editModel)
    }
    
    func updateShapesAssetForUndoAndRedo(editModel : EditVM) {
        // Shape Color
        if editModel.editShapeVM.shapesView.shapeImage != nil {
            editModel.editShapeVM.shapesView.shapeImage.image = editVM.editShapeVM.shapesView.shapeImage.image?.imageWithColor(color : editModel.editShapeVM.shapesColorOpacity.color)
            
            editModel.editShapeVM.shapesView.shapeImage.alpha = editModel.editShapeVM.shapesColorOpacity.opacityVal
            //Shape shadow color
            let shadowClr = editModel.editShapeVM.shapesShadowColorOpacity.color.withAlphaComponent(editModel.editShapeVM.shapesShadowColorOpacity.opacityVal)
            
            editModel.editShapeVM.shapesView.shapeImage.UIImageViewShadow(opacity: editModel.editShapeVM.shapesShadowColorOpacity.opacityVal, shadowColor: shadowClr, shadowBlurRadius: editModel.editShapeVM.shapesShadowBlur.radiusVal)
            
            if editModel.editShapeVM.isShapeGradientColor{
                let color = [editModel.editShapeVM.shapesGradientColor.startColor , editModel.editShapeVM.shapesGradientColor.endColor]
                
                let image = editVM.editShapeVM.shapesView.shapeImage.image?.maskWithGradientColor(color: color, degree: CGFloat(editModel.editShapeVM.shadowGradientColorDirectionSlider))
                editModel.editShapeVM.shapesView.shapeImage.image = image
            }
        }
    }
    
    @objc func deleteShapeTemplate() {
        modifyPerson { (editModel) in
            editModel.editShapesArr.remove(at: editVM.selectedShapeTag)
            editModel.editShapesVMArr.remove(at: editVM.selectedShapeTag)
            
            if editModel.selectedShapeTag > 0 {
                editModel.selectedShapeTag = editModel.editShapesVMArr.count - 1
                editModel.editShapeVM = editModel.editShapesVMArr[editModel.selectedShapeTag]
            } else {
                editModel.selectedShapeTag = 0
                if editModel.editShapesArr.indices.contains(editModel.selectedShapeTag) {
                    editModel.editShapeVM = editModel.editShapesVMArr[editModel.selectedShapeTag]
                }
            }
        }
    }
}
