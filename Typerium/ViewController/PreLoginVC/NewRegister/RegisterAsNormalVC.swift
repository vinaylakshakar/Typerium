//
//  RegisterAsNormalVC.swift
//  Typerium
//
//  Created by Admin on 23/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import Navajo_Swift

class RegisterAsNormalVC: BaseVC {
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var viewPassword: TPTextField!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var instructionLbl1: UILabel!
    @IBOutlet weak var stringthText: UILabel!
    @IBOutlet weak var instructionLbl2: UILabel!
    @IBOutlet weak var signUpBtn: UIButton!
    @IBOutlet weak var newPassStregth: UILabel!
    @IBOutlet weak var newPassPregress: UIProgressView!
    @IBOutlet weak var strengthViewHeight: NSLayoutConstraint!
    
    var validator: PasswordValidator!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initialSetup()
        setBackButton()
        
        let lengthRule = LengthRule(min: 6, max: 24)
        let lowercaseRule = RequiredCharacterRule(preset: .lowercaseCharacter)
        let uppercaseRule = RequiredCharacterRule(preset: .uppercaseCharacter)
        let decimalcaseRule = RequiredCharacterRule(preset: .decimalDigitCharacter)
        

        validator = PasswordValidator(rules: [lengthRule, uppercaseRule,lowercaseRule,decimalcaseRule])
        viewPassword.textfield.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)

    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        strengthViewHeight.constant = 0
    }
    
    @IBAction func signUpAction(_ sender: AnyObject) {
        guard let username = viewEmail.textfield.text, username.trimmingCharacters(in: .whitespaces).count > 0 else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "ENTER_EMAIL".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        let email = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard email.isValidEmail() else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "NOT_VALID_EMAIL".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
//        guard let password = viewPassword.textfield.text, password.trimmingCharacters(in: .whitespaces).count > 0 else {
//            viewPassword.setErrorState()
//            _APP_ALERT.popAlert(self, message: "ENTER_PASSWORD".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
//            return
//        }
        
        if  let password = viewPassword.textfield.text, let failingRules = validator.validate(password.trimmingCharacters(in: .whitespaces)) {
            viewPassword.setErrorState()
            let errorText = failingRules.map({ return $0.localizedErrorDescription }).joined(separator: "\n")
            _APP_ALERT.popAlert(self, message: errorText,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        var registerVM = RegisterViewModel()
        registerVM.email = email
        registerVM.password = viewPassword.textfield.text
        registerVM.loginType = LoginType.EMAIL_BASED.rawValue
        
        self.signUpBtn.alpha = 1.0
        
        Utils.showLoader()
        registerVM.createUser { (isSuccess, messageStr) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                guard isSuccess else {
                    _APP_ALERT.popAlert(self, message: messageStr, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
                    self.signUpBtn.alpha = 0.7
                    return
                }
                
                self.viewEmail.textfield.text = ""
                self.viewPassword.textfield.text = ""
                
                _APP_ALERT.popAlert(self, message: "VERIFY_EMAIL_ADDRESS".localized, messageType: .success, alertScreenType: .WithLargeTitleTextNavigation)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    AppLaunch.presentLogin(vc: self)
                }
            }
        }
    }
    
}

private extension RegisterAsNormalVC{
    func initialSetup() {
        let titleString = "SIGN_UP".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: titleString)
        attributedString.setColorForText(textForAttribute: titleString, withColor: .white)
        attributedString.setColorForText(textForAttribute: "UP".localized, withColor: UIColor(named: "textClr")!)
        
        titleLbl.attributedText = attributedString
        
        viewEmail.setTextfield(placeholderText: "EMAIL_LABEL".localized, floatingLabel: "EMAIL_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        viewPassword.setTextfield(placeholderText: "PASSWORD".localized, floatingLabel: "PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        
        Utils.setInitialLabelProp(instructionLbl1, textColor: .white, font: UIFont.regularFontOfSize(15), text: "SIGIN_UP_INSTURCTION_1".localized)
        Utils.setInitialLabelProp(instructionLbl2, textColor: .white, font: UIFont.regularFontOfSize(13), text: "SIGIN_UP_INSTURCTION_2".localized)
        Utils.setInitialButtonProp(signUpBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "SIGN_UP".localized)
        
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        let password = textField.text ?? ""
        let strength = Navajo.strength(ofPassword: password)
        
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
        strengthViewHeight.constant = password.isEmpty ? 0 : 40
        
        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }
}
