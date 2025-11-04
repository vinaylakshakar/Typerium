//
//  ForgotPasswordVC.swift
//  Typerium
//
//  Created by Admin on 21/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ForgotPasswordVC: BaseVC {
    //MARK: - IBOutlet -
    @IBOutlet weak var forgotpasswordLbl: UILabel!
    @IBOutlet weak var instructionLbl: UILabel!
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var resetPasswordBtn: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.initialSetup()
        setBackButton()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    //MARK:- IBAction -
    @IBAction func resetPasswordBtnPressed(_ sender: UIButton) {
        guard let username = viewEmail.textfield.text, username.trimmingCharacters(in: .whitespaces).count > 0 else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "ENTER_EMAIL".localized,messageType: .error,alertScreenType: .WithoutNavigation)
            return
        }
        
        let email = username.trimmingCharacters(in: .whitespaces).lowercased()
        guard email.isValidEmail() else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "NOT_VALID_EMAIL".localized,messageType: .error,alertScreenType: .WithoutNavigation)
            return
        }
        
        self.resetPasswordBtn.alpha = 1.0
        
        Utils.showLoader()
        LoginViewModel.forgotPassword(email: email) { (isSuccess) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                if isSuccess {
                    _APP_ALERT.popAlert(self, message: "CHECK_FORGOT_PASSWORD_EMAIL".localized, messageType: .success)
                    delay(2.0) {
                        self.navigationController?.popViewController(animated: true)
                    }
                } else {
                    _APP_ALERT.popAlert(self, message: "NOT_VALID_EMAIL".localized, messageType: .error)
                }
                
                self.resetPasswordBtn.alpha = 0.7
            }
        }
    }
    
    
    @IBAction func backBtnPressed(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
}

//MARK: - Private functions -
private extension ForgotPasswordVC{
    
    func initialSetup() {
        let loginStr = "FORGOT_PASSWORD_LABEL".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "PASSWORD_LABEL".localized, withColor: UIColor(named: "textClr")!)
        forgotpasswordLbl.attributedText = attributedString
        
        
        Utils.setInitialLabelProp(instructionLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "PASSWORD_INSTRUCTION".localized)
        viewEmail.setTextfield(placeholderText: "EMAIL_OR_USERNAME_LABEL".localized, floatingLabel: "EMAIL_OR_USERNAME_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        Utils.setInitialButtonProp(resetPasswordBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "RESET_PASSWORD".localized)
    }
    
}
