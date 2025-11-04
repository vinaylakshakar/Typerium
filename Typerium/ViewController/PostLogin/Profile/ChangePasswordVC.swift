//
//  ChangePasswordVC.swift
//  Typerium
//
//  Created by Admin on 14/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import Navajo_Swift


class ChangePasswordVC: BaseVC {
    @IBOutlet weak var oldPassword: TPTextField!
    @IBOutlet weak var newPassword: TPTextField!
    @IBOutlet weak var confrimPassword: TPTextField!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var newPassStregth: UILabel!
    @IBOutlet weak var newPassPregress: UIProgressView!
    @IBOutlet weak var changePasswordBtn: UIButton!
    @IBOutlet weak var npStrengthView: UIView!
    @IBOutlet weak var npStrengthViewHeight: NSLayoutConstraint!
    @IBOutlet weak var cpStrengthView: UIView!
    @IBOutlet weak var cpStrengthViewHeight: NSLayoutConstraint!
    @IBOutlet weak var stringthText: UILabel!
    var validator: PasswordValidator!
    @IBOutlet weak var cfPassStregth: UILabel!
    @IBOutlet weak var cfPassPregress: UIProgressView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initialSetup()
        setBackButton()
        let lengthRule = LengthRule(min: 6, max: 24)
        let lowercaseRule = RequiredCharacterRule(preset: .lowercaseCharacter)
        let uppercaseRule = RequiredCharacterRule(preset: .uppercaseCharacter)
        let decimalcaseRule = RequiredCharacterRule(preset: .decimalDigitCharacter)
        

        validator = PasswordValidator(rules: [lengthRule, uppercaseRule,lowercaseRule,decimalcaseRule])
        newPassword.textfield.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
        confrimPassword.textfield.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
        newPassPregress.progress = 0
        npStrengthViewHeight.constant = 5
    }
    
    @IBAction func changePasswordAction(_ sender: AnyObject) {
        self.view.endEditing(true)
        
        guard let currentPin = oldPassword.textfield.text,  currentPin.trimmingCharacters(in: .whitespaces).count > 0 else {
           oldPassword.setErrorState()
            _APP_ALERT.popAlert(self, message: "ID_PIN_NEEDED_OLD".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        guard let newPin = newPassword.textfield.text,  newPin.trimmingCharacters(in: .whitespaces).count > 0 else {
            newPassword.setErrorState()
            _APP_ALERT.popAlert(self, message: "ID_PIN_NEEDED_NEW".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        if  let password = newPassword.textfield.text, let failingRules = validator.validate(password.trimmingCharacters(in: .whitespaces)) {
            newPassword.setErrorState()
            let errorText = failingRules.map({ return $0.localizedErrorDescription }).joined(separator: "\n")
            _APP_ALERT.popAlert(self, message: errorText,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        guard currentPin != newPin else {
            _APP_ALERT.popAlert(self, message: "ID_INVALID_NEW_PIN".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        guard let confrmPin = confrimPassword.textfield.text,  confrmPin.trimmingCharacters(in: .whitespaces).count > 0 else {
            confrimPassword.setErrorState()
            _APP_ALERT.popAlert(self, message: "ID_PIN_NEEDED_CONFIRM".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        if  let password = confrimPassword.textfield.text, let failingRules = validator.validate(password.trimmingCharacters(in: .whitespaces)) {
            confrimPassword.setErrorState()
            let errorText = failingRules.map({ return $0.localizedErrorDescription }).joined(separator: "\n")
            _APP_ALERT.popAlert(self, message: errorText,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        guard newPin == confrmPin else {
            _APP_ALERT.popAlert(self, message: "ID_PIN_NOT_MATCH".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        Utils.showLoader()
        UserInfoViewModel.changePassword(currentPass: currentPin, newPass: newPin) { (isSuccess, messageStr) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                guard isSuccess else {
                    ErrorHandler.alertWithError(message: messageStr)
                    return
                }
                
                self.oldPassword.textfield.text = ""
                self.newPassword.textfield.text = ""
                self.confrimPassword.textfield.text = ""
                _APP_ALERT.popAlert(self, message: messageStr, messageType: .success, alertScreenType: .WithNormalNaigation)
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
}

extension ChangePasswordVC : TPTextFieldDelegate{
    func tpTextFieldDidBeginEditing(_ textField: UITextField) {
        
    }
    
    func tpTextFieldDidEndEditing(_ textField: UITextField) {
        guard let text = textField.text else {
            return
        }
        if textField == newPassword{
            npStrengthView.isHidden = text.isEmpty
            npStrengthViewHeight.constant = text.isEmpty ? 0 : 40
            UIView.animate(withDuration: 0.5) {
                self.view.layoutIfNeeded()
            }
        }else if textField == confrimPassword{
            cpStrengthView.isHidden = text.isEmpty
            cpStrengthViewHeight.constant = text.isEmpty ? 0 : 40
            UIView.animate(withDuration: 0.5) {
                self.view.layoutIfNeeded()
            }
        }
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        let password = textField.text ?? ""
        let strength = Navajo.strength(ofPassword: password)
        
        if textField == newPassword.textfield{
            npStrengthView.isHidden = false
            npStrengthViewHeight.constant = 40
            UIView.animate(withDuration: 0.5) {
                self.view.layoutIfNeeded()
            }
            switch strength {
            case .veryWeak:
                newPassPregress.progress = 28/100
                newPassPregress.tintColor = UIColor(named: "orange")
                newPassStregth.textColor = UIColor(named: "orange")
            case .weak:
                newPassPregress.progress = 40/100
                newPassStregth.textColor = UIColor(named: "orange")
                newPassPregress.tintColor = UIColor(named: "orange")
            case .reasonable:
                newPassPregress.progress = 60/100
                newPassStregth.textColor = UIColor(named: "strongClr")
                newPassPregress.tintColor = UIColor(named: "strongClr")
            case .strong:
                newPassPregress.progress = 80/100
                newPassStregth.textColor = UIColor(named: "strongClr")
                newPassPregress.tintColor = UIColor(named: "strongClr")
            case .veryStrong:
                newPassPregress.progress = 100/100
                newPassStregth.textColor = UIColor(named: "strongClr")
                newPassPregress.tintColor = UIColor(named: "strongClr")
            }

            newPassStregth.text = Navajo.localizedString(forStrength: strength)
            stringthText.isHidden = password.isEmpty
            newPassStregth.isHidden = password.isEmpty
            newPassPregress.isHidden = password.isEmpty
        }else if textField == confrimPassword.textfield{
            cpStrengthView.isHidden = false
            cpStrengthViewHeight.constant = 40
            UIView.animate(withDuration: 0.5) {
                self.view.layoutIfNeeded()
            }
            switch strength {
            case .veryWeak:
                cfPassPregress.progress = 28/100
                cfPassPregress.tintColor = UIColor(named: "orange")
                cfPassStregth.textColor = UIColor(named: "orange")
            case .weak:
                cfPassPregress.progress = 40/100
                cfPassStregth.textColor = UIColor(named: "orange")
                cfPassPregress.tintColor = UIColor(named: "orange")
            case .reasonable:
                cfPassPregress.progress = 60/100
                cfPassStregth.textColor = UIColor(named: "strongClr")
                cfPassPregress.tintColor = UIColor(named: "strongClr")
            case .strong:
                cfPassPregress.progress = 80/100
                cfPassStregth.textColor = UIColor(named: "strongClr")
                cfPassPregress.tintColor = UIColor(named: "strongClr")
            case .veryStrong:
                cfPassPregress.progress = 100/100
                cfPassStregth.textColor = UIColor(named: "strongClr")
                cfPassPregress.tintColor = UIColor(named: "strongClr")
            }

            cfPassStregth.text = Navajo.localizedString(forStrength: strength)
        }
        
        
    }
}

private extension ChangePasswordVC{
    func initialSetup() {
//        newPassword.tpTextFieldDelegate = self
//        confrimPassword.tpTextFieldDelegate = self
        let titleString = "CHANGE_PASSWORD_LABEL".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: titleString)
        attributedString.setColorForText(textForAttribute: titleString, withColor: .white)
        attributedString.setColorForText(textForAttribute: "PASSWORD_LABEL".localized, withColor: UIColor(named: "textClr")!)
        titleLbl.attributedText = attributedString
        oldPassword.setTextfield(placeholderText: "OLD_PASSWORD".localized, floatingLabel: "OLD_PASSWORD_FLOATING".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        newPassword.setTextfield(placeholderText: "NEW_PASSWORD".localized, floatingLabel: "NEW_PASSWORD_FLOATING".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        confrimPassword.setTextfield(placeholderText: "CONFIRM_PASSWORD".localized, floatingLabel: "CONFIRM_PASSWORD_FLOATING".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        Utils.setInitialButtonProp(changePasswordBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "CHANGE_PASSWORD_LABEL".localized)
        
    }
}
