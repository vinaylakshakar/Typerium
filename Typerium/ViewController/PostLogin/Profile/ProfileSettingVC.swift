//
//  ProfileSettingVC.swift
//  Typerium
//
//  Created by Admin on 07/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SDWebImage
import MobileCoreServices
import CropViewController

class ProfileSettingVC: BaseVC {
    @IBOutlet weak var tableView: UITableView!
    
    var placeHolder = ["","EMAIL".localized, "USERNAME".localized, "FIRST_NAME".localized, "LAST_NAME".localized, "DESCRIPTION".localized, "SAVE".localized]
    
    var croppingStyle = CropViewCroppingStyle.default
    var image: UIImage? = nil
    
    var firstName: String = UserInfoViewModel.firstName
    var lastName: String = UserInfoViewModel.lastName
    var desc: String = UserInfoViewModel.desc
    var username: String = UserInfoViewModel.username
    
    var usernameCell: TextFieldCell!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "EDIT_PROFILE".localized
        registerCell()
        setBackButton()
        
        if _APP_MANAGER.currentUserLoginType == LoginType.EMAIL_BASED.rawValue {
            placeHolder.insert("CHANGE_PASSWORD_LABEL".localized, at: placeHolder.count - 1)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        setShadowGradient()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    func setData() {
        firstName = UserInfoViewModel.firstName
        lastName = UserInfoViewModel.lastName
        desc = UserInfoViewModel.desc
        username = UserInfoViewModel.username
        
        tableView.reloadData()
    }
}

extension ProfileSettingVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return placeHolder.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileSettingImageCell", for: indexPath) as! ProfileSettingImageCell
            cell.selectionStyle = .none
            
//            if image != nil {
//                cell.imgProfile.image = image
//            } else if let urlStr = UserInfoViewModel.profilePicUrl {
//                cell.imgProfile.sd_setImage(with: URL(string: urlStr))
//            } else {
//                cell.imgProfile.image = UIImage(named: "defaultProfile")
//            }
            _APP_MANAGER.setProfileImage(imageView: cell.imgProfile)
            
            cell.btnEdit.addTarget(self, action: #selector(profileImageBtnPressed(_ :)), for: .touchUpInside)
            
            return cell
        } else if placeHolder[indexPath.row] == "CHANGE_PASSWORD_LABEL".localized || placeHolder[indexPath.row] == "SAVE".localized {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileButtonCell", for: indexPath) as! ProfileButtonCell
            cell.selectionStyle = .none
            if placeHolder[indexPath.row] == "SAVE".localized {
                cell.btn.backgroundColor = UIColor(named: "textClr")
                cell.btn.setTitleColor(UIColor(named: "blackClr"), for: .normal)
                cell.btn.titleLabel?.font = UIFont.boldFontOfSize(17)
            } else {
                cell.btn.backgroundColor = UIColor.clear
                cell.btn.setTitleColor(UIColor(named: "textClr"), for: .normal)
                cell.btn.titleLabel?.font = UIFont.boldFontOfSize(15)
            }
            cell.btn.setTitle(placeHolder[indexPath.row], for: .normal)
            cell.btn.tag = indexPath.row
            cell.btn.addTarget(self, action: #selector(btnAction(sender:)), for: .touchUpInside)
            return cell
        } else if placeHolder[indexPath.row] == "DESCRIPTION".localized {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TextViewCell", for: indexPath) as! TextViewCell
            cell.selectionStyle = .none
            
            cell.delegate = self
            if desc.count > 0 {
                cell.textView.text = desc
            }
            
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "TextFieldCell", for: indexPath) as! TextFieldCell
            cell.setPlaceHolder(placeHolderString : placeHolder[indexPath.row], index: indexPath.row)
            cell.selectionStyle = .none
            cell.textField.textfield.delegate = self
            cell.textField.textfield.accessibilityIdentifier = placeHolder[indexPath.row]
            
            cell.textField.textfield.isEnabled = true
            cell.textField.alpha = 1.0
            cell.textField.textfield.text = ""
            if placeHolder[indexPath.row] == "EMAIL".localized {
                cell.textField.textfield.text = UserInfoViewModel.email
                cell.textField.textfield.isEnabled = false
                cell.textField.alpha = 0.7
            } else if placeHolder[indexPath.row] == "FIRST_NAME".localized {
                cell.textField.textfield.text = firstName
            } else if placeHolder[indexPath.row] == "LAST_NAME".localized {
                cell.textField.textfield.text = lastName
            } else if placeHolder[indexPath.row] == "USERNAME".localized {
                if UserInfoViewModel.username.count > 0 {
                    cell.textField.textfield.isEnabled = false
                    cell.textField.alpha = 0.7
                } else {
                    usernameCell = cell
                    cell.textField.textfield.addTarget(self, action: #selector(textDidChange(_:)), for: .editingChanged)
                    self.hideStatus()
                }
                
                cell.textField.textfield.text = username
            }
            
            return cell
        }
    }
}

private extension ProfileSettingVC {
    func registerCell()  {
        tableView.register(UINib(nibName: "TextFieldCell", bundle: Bundle.main), forCellReuseIdentifier: "TextFieldCell")
        tableView.register(UINib(nibName: "TextViewCell", bundle: Bundle.main), forCellReuseIdentifier: "TextViewCell")
        tableView.register(UINib(nibName: "ProfileButtonCell", bundle: Bundle.main), forCellReuseIdentifier: "ProfileButtonCell")
        tableView.register(UINib(nibName: "ProfileSettingImageCell", bundle: Bundle.main), forCellReuseIdentifier: "ProfileSettingImageCell")
    }
    
    @objc func btnAction(sender : UIButton) {
        if placeHolder[sender.tag] == "SAVE".localized {
            self.view.endEditing(true)
            
            Utils.showLoader()
            if UserInfoViewModel.username.count == 0 && username.count >= 7 {
                self.checkUsername(str: username) { (isSuccess) in
                    DispatchQueue.main.async {
                        if isSuccess {
                            self.checkImageAndSave(saveUsername: true)
                        } else {
                            Utils.hideLoader()
                            self.usernameAvlStatus(status: false)
                        }
                    }
                }
            } else {
                checkImageAndSave(saveUsername: false)
            }
        } else if placeHolder[sender.tag] == "CHANGE_PASSWORD_LABEL".localized {
            let changePassword = self.storyboard?.instantiateViewController(withIdentifier: "ChangePasswordVC") as! ChangePasswordVC
            self.navigationController?.pushViewController(changePassword, animated: true)
        }
    }
    
    func checkImageAndSave(saveUsername: Bool) {
        if self.image != nil {
            guard let imageData = self.image!.jpegData(compressionQuality: 1.0) else {
                return
            }
            
            let fileName = "Img-\(Date().toMillis() ?? 1111).jpg"
            let path = "profileImages/\(fileName)"
            _firebase.uploadToFirebaseStorage(data: imageData, path: path, contentType: "image/jpeg") { (isSuccess, urlStr) in
                if isSuccess {
                    self.saveProfileData(saveUsername: saveUsername, imageUrl: urlStr)
                } else {
                    Utils.hideLoader()
                    _APP_ALERT.popAlert(self, message: "ID_NETWORK_ISSUE_MESSAGE".localized, messageType: .error, alertScreenType: .ProfileAlert)
                }
            }
        } else {
            saveProfileData(saveUsername: saveUsername)
        }
    }
    
    func saveProfileData(saveUsername: Bool, imageUrl: String? = nil) {
        _firebase.updateUserProfile(firstName: firstName, lastName: lastName, desc: desc, username: saveUsername ? username : nil,  imageUrl: imageUrl, blockCompletedWithStatus: { (isSuccess) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                guard isSuccess else {
                    _APP_ALERT.popAlert(self, message: "ID_NETWORK_ISSUE_MESSAGE".localized, messageType: .error, alertScreenType: .ProfileAlert)
                    return
                }
                
                _APP_ALERT.popAlert(self, message: "ID_PROFILE_UPDATED".localized, messageType: .success, alertScreenType: .ProfileAlert)
                self.setData()
            }
        })
    }
}

//MARK: Camera functionality
extension ProfileSettingVC {
    @objc func profileImageBtnPressed(_ sender: AnyObject) {
        croppingStyle = .circular
        addImageBtnPressed(sender as! UIButton)
    }
    
    // MARK: Helper Methods
    func addImageBtnPressed(_ sender: UIButton) {
        let alert = UIAlertController(title: "ID_CHOOSE_PHOTO".localized, message: nil, preferredStyle: .actionSheet)
        let cameraAction = UIAlertAction(title: "ID_TAKE_PHOTO".localized, style: .default){
            UIAlertAction in
            self.openCamera(animated: true, sender: sender)
        }
        let galleryAction = UIAlertAction(title: "ID_CHOOSE_PHOTO".localized, style: .default){
            UIAlertAction in
            self.openGallery(animated: true, sender: sender)
        }
        let deletePhotoAction = UIAlertAction(title: "DELETE_PHOTO".localized, style: .default){
            UIAlertAction in
            self.saveProfileData(saveUsername: false,imageUrl: "")
            
        }
        let cancelAction = UIAlertAction(title: "ID_BUTTON_LABEL_CANCEL".localized, style: .cancel){
            UIAlertAction in
        }
        
        // Add the actions
        alert.addAction(cameraAction)
        alert.addAction(galleryAction)
        if let urlStr = UserInfoViewModel.profilePicUrl, !urlStr.isEmpty {
            alert.addAction(deletePhotoAction)
        }
        alert.addAction(cancelAction)
        
        if IPAD {
            if let popoverController = alert.popoverPresentationController {
                popoverController.sourceView = sender
                popoverController.sourceRect = sender.bounds
            }
        }
        
        self.present(alert, animated: true, completion: nil)
    }
    
    func openGallery(animated: Bool, sender: UIButton){
        let imagePicker = UIImagePickerController()
        imagePicker.modalPresentationStyle = .popover
        imagePicker.popoverPresentationController?.sourceView = sender
        imagePicker.preferredContentSize = CGSize(width: 320, height: 568)
        imagePicker.sourceType = .photoLibrary
        imagePicker.mediaTypes = [kUTTypeImage as String]
        imagePicker.allowsEditing = false
        imagePicker.delegate = self
        self.present(imagePicker, animated: animated, completion: nil)
    }
    
    func openCamera(animated: Bool, sender: UIButton){
        if(UIImagePickerController .isSourceTypeAvailable(.camera)){
            let imagePicker = UIImagePickerController()
            imagePicker.sourceType = .camera
            imagePicker.mediaTypes = [kUTTypeImage as String]
            imagePicker.delegate = self
            self.present(imagePicker, animated: animated, completion: nil)
        } else {
            noCamera()
        }
    }
    
    func noCamera(){
        let alertVC = UIAlertController(
            title: "ID_NO_CAMERA_LABEL".localized,
            message: "ID_NO_CAMERA_MESSAGE".localized,
            preferredStyle: .alert)
        let okAction = UIAlertAction(
            title: "ID_BUTTON_LABEL_OK".localized,
            style:.default,
            handler: nil)
        alertVC.addAction(okAction)
        present(
            alertVC,
            animated: true,
            completion: nil)
    }
}

extension ProfileSettingVC: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = (info[UIImagePickerController.InfoKey.originalImage] as? UIImage) else { return }
        
        let cropController = CropViewController(croppingStyle: croppingStyle, image: image)
        cropController.delegate = self
        
        cropController.doneButtonTitle = "ID_BUTTON_LABEL_DONE".localized
        cropController.cancelButtonTitle = "ID_BUTTON_LABEL_CANCEL".localized
        
        //If profile picture, push onto the same navigation stack
        if croppingStyle == .circular {
            if picker.sourceType == .camera {
                picker.dismiss(animated: true, completion: {
                    self.present(cropController, animated: true, completion: nil)
                })
            } else {
                picker.pushViewController(cropController, animated: true)
            }
        } else {
            picker.dismiss(animated: true, completion: {
                self.present(cropController, animated: true, completion: nil)
            })
        }
    }
}

extension ProfileSettingVC: CropViewControllerDelegate {
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        
        self.image = image
        cropViewController.dismiss(animated: true, completion: nil)
        tableView.reloadData()
    }
}

extension ProfileSettingVC: TextViewCellDelegate {
    func getTextViewVal(str: String) {
        desc = str
    }
}

extension ProfileSettingVC: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        textField.autocorrectionType = .no
        textField.keyboardType = .default
        
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string == "" {
            return true
        }
        if textField.accessibilityIdentifier == "USERNAME".localized{
            let  char = string.cString(using: String.Encoding.utf8)!
            let isBackSpace = strcmp(char, "\\b") == -92 ? true : false
            
            guard !isBackSpace else {
                return false
            }
            
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            if !(updatedText.count <= 30) {
                return false
            }
        }
        
        return string.checkUsername()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.accessibilityIdentifier == "FIRST_NAME".localized {
            firstName = textField.text ?? ""
        } else if textField.accessibilityIdentifier == "LAST_NAME".localized {
            lastName = textField.text ?? ""
        } else if textField.accessibilityIdentifier == "USERNAME".localized {
            username = (textField.text ?? "").lowercased()
        }
    }
    
    @objc func textDidChange(_ textField: UITextField) {
        if textField.accessibilityIdentifier == "USERNAME".localized{
            updateLabelCount(stringCount: textField.text?.count ?? 0)
        }
        
        if let text = textField.text, text.count >= 7 {
            checkUsername(str: text.lowercased()) { (isSuccess) in
                if isSuccess {
                    self.usernameAvlStatus(status: true)
                } else {
                    self.usernameAvlStatus(status: false)
                }
            }
        } else {
//            if textField.text?.count ?? 0 > 0 {
//                 self.usernameAvlStatus(status: false)
//            } else {
            hideStatus()
//            }
        }
    }
    
    func checkUsername(str: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        _firebase.checkUsernameAvl(str: str) { (isSuccess) in
            blockCompletedWithStatus(isSuccess)
        }
    }
    
    func usernameAvlStatus(status: Bool) {
        self.usernameCell.userNameAvaialbel.isHidden = false
        
        if status {
            Utils.setInitialLabelProp(self.usernameCell.lblUserNameAvl, textColor: UIColor(named: "BlueBackClr")!, font: UIFont.regularFontOfSize(13.0), text: "ID_USERNAME_AVL".localized)
            self.usernameCell.imgUserNameAvl.image = UIImage(named: "check")
        } else {
            Utils.setInitialLabelProp(self.usernameCell.lblUserNameAvl, textColor: UIColor(named: "orange")!, font: UIFont.regularFontOfSize(13.0), text: "ID_USERNAME_NOT_AVL".localized)
            self.usernameCell.imgUserNameAvl.image = UIImage(named: "cross")
        }
    }
    
    func hideStatus() {
        self.usernameCell.userNameAvaialbel.isHidden = true
    }
    
    func updateLabelCount(stringCount: Int) {
            self.usernameCell.userNameCountLabel.isHidden = self.usernameCell.userNameCountLabel.text?.count == 0 ? true : false
            self.usernameCell.userNameCountLabel.text = "\(stringCount)/30"
    }
}
