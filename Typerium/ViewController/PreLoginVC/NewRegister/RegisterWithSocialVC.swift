//
//  RegisterWithSocialVC.swift
//  Typerium
//
//  Created by Admin on 23/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class RegisterWithSocialVC: BaseVC {
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var instructionLbl1: UILabel!
    @IBOutlet weak var instructionLbl2: UILabel!
    @IBOutlet weak var signUpBtn: UIButton!
    
    var registerVM : RegisterViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initialSetup()
        setBackButton()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
    }

    @IBAction func signUpAction(_ sender: AnyObject) {
        guard let emailText = viewEmail.textfield.text, emailText.trimmingCharacters(in: .whitespaces).count > 0 else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "ENTER_EMAIL".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        let email = emailText.trimmingCharacters(in: .whitespaces).lowercased()
        guard email.isValidEmail() else {
            viewEmail.setErrorState()
            _APP_ALERT.popAlert(self, message: "NOT_VALID_EMAIL".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        registerVM.email = email
        _APP_MANAGER.registerFBUser(registerVM: registerVM)
    }
    
}

private extension RegisterWithSocialVC{
    func initialSetup() {
        let titleString = "SIGN_UP".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: titleString)
        attributedString.setColorForText(textForAttribute: titleString, withColor: .white)
        attributedString.setColorForText(textForAttribute: "UP".localized, withColor: UIColor(named: "textClr")!)
        
        titleLbl.attributedText = attributedString
        
        viewEmail.setTextfield(placeholderText: "EMAIL_LABEL".localized, floatingLabel: "EMAIL_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        
        Utils.setInitialLabelProp(instructionLbl1, textColor: .white, font: UIFont.regularFontOfSize(15), text: "SIGIN_UP_INSTURCTION_1".localized)
        Utils.setInitialLabelProp(instructionLbl2, textColor: .white, font: UIFont.regularFontOfSize(13), text: "SIGIN_UP_INSTURCTION_2".localized)
        
        Utils.setInitialButtonProp(signUpBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "SIGN_UP".localized)
        
    }
}
