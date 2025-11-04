//
//  EditVC+Effects.swift
//  Typerium
//
//  Created by Admin on 29/07/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

//MARK:- ADD EFFECTS -
extension EditVC : EffectsVCDelegate{
    func getSelectedEffect(image : UIImage, id : String, is_premium: Bool) {
        if is_premium && !_APP_MANAGER.isSubscriptionActive{
            let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
            _APP_DELEGATE.window?.rootViewController?.present(pro, animated: true, completion: nil)
        }else if id == "-1"{
            removeEffect()
        } else{
            addEffects(image : image, id : id)
        }
    }
    
    func removeEffect()  {
        editVM.effectsView.removeFromSuperview()
        modifyPerson { (editModel) in
            editModel.effectsView = UIImageView()
            editModel.effectID = "0"
            editModel.isEffectImageUpdated = false
        }
       
    }
    
    func addEffects(image : UIImage, id : String)  {
        for view in editView.subviews {
            if view.tag == usedEffectTag, let shape = view as? UIImageView{
                shape.removeFromSuperview()
            }
        }
        
        let effectImage = UIImageView(image: image)
        effectImage.contentMode = .scaleAspectFill
        effectImage.tag = usedEffectTag
        effectImage.frame = editView.bounds
        effectImage.alpha = 0.5
        editView.insertSubview(effectImage, at: 0)
        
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
        
        modifyPerson { (editModel) in
            editModel.effectsView = effectImage
            editModel.effectID = id
            if editModel.id != nil {
                editModel.isEffectImageUpdated = true
            }
        }
    }
    
    
    
    func addUpdateEffectObject(editModel : EditVM) {
        for view in editView.subviews {
            if view.tag == usedEffectTag, let shape = view as? UIImageView{
                shape.removeFromSuperview()
            }
        }
        //editView.addSubview(editModel.effectsView)
        editView.insertSubview(editModel.effectsView, at: 0)
    }
    
    func updateContrastOfEffects(editModel : EditVM) {
        guard editModel.isEffectAdjustmentUpdated.contrast else {
            return
        }
        for view in editView.subviews {
            if view.tag == usedEffectTag, let effect = view as? UIImageView{
                contrastFilter.setValue(NSNumber(value: editModel.effectAdjustment.contrast), forKey: kCIInputContrastKey)
                if let outputImage = contrastFilter.outputImage{
                    if let cgimg = context.createCGImage(outputImage, from: outputImage.extent){
                        let newUIImage = UIImage(cgImage: cgimg)
                        effect.image = newUIImage
                        aCIImageForColorise = CIImage(cgImage: newUIImage.cgImage!)
                        colorCubeFilter.setValue(self.aCIImageForColorise, forKey: kCIInputImageKey)
                    }
                }
            }
        }
    }
    
    func updateBrightnessOfEffects(editModel : EditVM) {
        guard editModel.isEffectAdjustmentUpdated.bringhtness else {
            return
        }
        for view in editView.subviews {
            if view.tag == usedEffectTag, let effect = view as? UIImageView{
                contrastFilter.setValue(NSNumber(value: editModel.effectAdjustment.bringhtness), forKey: kCIInputBrightnessKey)
                if let outputImage = contrastFilter.outputImage{
                    if let imageRef = context.createCGImage(outputImage, from: outputImage.extent){
                        let newUIImage = UIImage(cgImage: imageRef)
                        effect.image = newUIImage
                        aCIImageForColorise = CIImage(cgImage: newUIImage.cgImage!)
                        colorCubeFilter.setValue(self.aCIImageForColorise, forKey: kCIInputImageKey)
                    }
                }
            }
        }
    }
    
    func updateSaturationOfEffects(editModel : EditVM) {
        guard editModel.isEffectAdjustmentUpdated.saturation else {
            return
        }
        for view in editView.subviews {
            if view.tag == usedEffectTag, let effect = view as? UIImageView{
                contrastFilter.setValue(NSNumber(value: editModel.effectAdjustment.saturation), forKey: kCIInputSaturationKey)
                if let outputImage = contrastFilter.outputImage{
                    if let imageRef = context.createCGImage(outputImage, from: outputImage.extent){
                        let newUIImage = UIImage(cgImage: imageRef)
                        effect.image = newUIImage
                        aCIImageForColorise = CIImage(cgImage: newUIImage.cgImage!)
                        colorCubeFilter.setValue(self.aCIImageForColorise, forKey: kCIInputImageKey)
                    }
                }
            }
        }
    }
}
