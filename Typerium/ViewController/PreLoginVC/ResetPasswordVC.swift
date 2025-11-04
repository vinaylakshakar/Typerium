//
//  ResetPasswordVC.swift
//  Typerium
//
//  Created by Admin on 22/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ResetPasswordVC: BaseVC {

    //MARK: - IBOutlet -
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var passwordStrengthLbl: UILabel!
    @IBOutlet weak var passwordView: TPTextField!
    @IBOutlet weak var confirmPasswordView: TPTextField!
    @IBOutlet weak var resetPasswordBtn: UIButton!
    @IBOutlet weak var progressBar: UIProgressView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initialSetup()
        setBackButton()
    }
    
    @IBAction func resetBtnPressed(_ sender: UIButton) {
        _APP_ALERT.popAlert(self, message: "Your password has been updated succesfully.", messageType: .success, alertScreenType: .WithNormalNaigation)
        sender.setSpinner(true)
    }

}
//MARK:- Private functions -
private extension ResetPasswordVC{
    
    func initialSetup() {
        let loginStr = "RESET_PASSWORD_LABEL".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "PASSWORD_LABEL".localized, withColor: UIColor(named: "textClr")!)
        titleLbl.attributedText = attributedString
        
        passwordView.setTextfield(placeholderText: "PASSWORD_LABEL".localized, floatingLabel: "PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        confirmPasswordView.setTextfield(placeholderText: "RE_TYPE_PASSWORD".localized, floatingLabel: "RE_TYPE_PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        
        Utils.setInitialButtonProp(resetPasswordBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "RESET_PASSWORD".localized)
        
        setPasswordStrength(strengthString: "PASSWORD_STRENGTH_STRONG".localized, type: "STRONG".localized, color: UIColor(named: "strongClr")!)
        
    }
    //MARK: - Set password strength UI -
    func setPasswordStrength(strengthString : String, type : String , color : UIColor) {
        let loginStr = strengthString
               let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
               attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
               attributedString.setColorForText(textForAttribute: type, withColor: color)
               passwordStrengthLbl.attributedText = attributedString
    }
    
}
