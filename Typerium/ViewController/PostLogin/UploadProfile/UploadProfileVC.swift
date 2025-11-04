//
//  UploadProfileVC.swift
//  Typerium
//
//  Created by Admin on 23/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class UploadProfileVC: BaseVC {

    //MARK: - IBOutlet -
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var imageLabel: UILabel!
    @IBOutlet weak var instructionLbl: UILabel!
    @IBOutlet weak var saveBtn: UIButton!
    @IBOutlet weak var skipBtn: UIButton!
    @IBOutlet weak var cameraBtn: UIButton!
    @IBOutlet weak var avtarImage: UIImageView!
    
    let IMAGE_MAX_SIZE = CGSize(width: 1242, height: 1242)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    @IBAction func saveBtnPressed(_ sender: UIButton) {
        _APP_ALERT.popAlert(self, message: "Your password has been updated succesfully.",messageType: .success, alertScreenType: .WithoutNavigation, alertType: .progress, progressString: "25%")
    }

    @IBAction func cameraBtnPressed(_ sender: UIButton) {
        addPhoto()
    }
    @IBAction func skipBtnPressed(_ sender: UIButton) {}
    
}

//MARK: - Private functions -
private extension UploadProfileVC{
    
    func initialSetup() {
        let titleStr = "WELCOME_STRIFE.SYN".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: titleStr)
        attributedString.setColorForText(textForAttribute: titleStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "STRIFE_SYN".localized, withColor: UIColor(named: "textClr")!)
        titleLbl.attributedText = attributedString
        
        
        Utils.setInitialLabelProp(instructionLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "PROFILE_INSTRUCTIONS".localized)
        
        Utils.setInitialButtonProp(saveBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "SAVE".localized)
        Utils.setInitialButtonProp(skipBtn, titleColor: UIColor(named: "textClr")!, font: UIFont.regularFontOfSize(15), text: "SKIP".localized)
    }
    
}

//MARK: UIImagePickerControllerDelegate
extension UploadProfileVC: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func addPhoto() {
        let imagePicker =  UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor:UIColor.black]
        
        
        imagePicker.sourceType = .photoLibrary
        self.present(imagePicker, animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[.originalImage] as? UIImage {
            let newImage = self.imageResize(image: pickedImage)
            avtarImage.image = newImage
            cameraBtn.setImage(UIImage(named: "edit"), for: .normal)
            imageLabel.isHidden = true
        }
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imageResize(image : UIImage) -> UIImage{
        var newImage = image
        let imageSize = image.size
        let width = imageSize.width
        let height = imageSize.height
        if width != height {
            let newDimension = min(width, height)
            let widthOffset = (width - newDimension) / 2
            let heightOffset = (height - newDimension) / 2
            UIGraphicsBeginImageContextWithOptions(CGSize(width: newDimension, height: newDimension), false, 1.0)
            newImage.draw(at: CGPoint(x: -widthOffset, y: -heightOffset))
            newImage = UIGraphicsGetImageFromCurrentImageContext()!
            UIGraphicsEndImageContext()
        }
        let resizedSize = IMAGE_MAX_SIZE
        UIGraphicsBeginImageContextWithOptions(resizedSize, false, 1.0)
        newImage.draw(in: CGRect(origin: CGPoint.zero, size: resizedSize))
        newImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext();
        
        return newImage
    }
}
