//
//  RegisterVC.swift
//  Typerium
//
//  Created by Admin on 22/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class RegisterVC: BaseVC {
    //MARK: - IBOutlet -
    @IBOutlet weak var viewUserName: TPTextField!
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var viewPassword: TPTextField!
    @IBOutlet weak var viewReTypePassword: TPTextField!
    @IBOutlet weak var facebookLoginLbl: UILabel!
    @IBOutlet weak var termsLlb: UILabel!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var registerBtn: UIButton!
    @IBOutlet weak var instructionLbl: UILabel!
    @IBOutlet weak var passwordStrengthLbl: UILabel!
    
    // MARK:- Life Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.customiseNavigationToLargeTitle()
        self.title = "REGISTER".localized
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.navigationBar.prefersLargeTitles = false
    }
    
    //MARK: - IBAction -
    @IBAction func loginBtnPressed(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func registerBtnPressed(_ sender: UIButton) {
        let resetVC = UIStoryboard(name: AppStoryboard.Profile.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "UploadProfileVC")  as! UploadProfileVC
        self.navigationController?.pushViewController(resetVC, animated: true)
    }
    
    @IBAction func checkBtnPressed(_ sender: UIButton) {
    }
    
    
}
//MARK: -PRIVATE FUNCTIONS-
private extension RegisterVC{
    //MARK: - SET ALL THE INITIAL LAYOUT -
    func initialSetup() {
        let registerStr = "TERMS_PRIVACY".localized
        let attributes = [NSAttributedString.Key.font: UIFont.regularFontOfSize(12)]
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: registerStr, attributes: attributes as [NSAttributedString.Key : Any])
        attributedString.setColorForText(textForAttribute: registerStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "TERMS_CONDITION".localized, withColor: UIColor(named: "textClr")!)
        attributedString.setColorForText(textForAttribute: "PRIVACY_POLICY".localized, withColor: UIColor(named: "textClr")!)
        termsLlb.attributedText = attributedString
        
        Utils.setInitialLabelProp(instructionLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "INSTRUCTION_LABEL".localized)
        
        viewUserName.setTextfield(placeholderText: "USERNAME".localized, floatingLabel: "USERNAME_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        viewEmail.setTextfield(placeholderText: "EMAIL".localized, floatingLabel: "EMAIL_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        viewPassword.setTextfield(placeholderText: "PASSWORD_LABEL".localized, floatingLabel: "PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        viewReTypePassword.setTextfield(placeholderText: "RE_TYPE_PASSWORD".localized, floatingLabel: "RE_TYPE_PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        
        
        
        Utils.setInitialLabelProp(facebookLoginLbl, textColor: .white, font: UIFont.boldFontOfSize(17), text: "CONTINUE_WITH_FACEBOOK".localized)
        Utils.setInitialButtonProp(registerBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "REGISTER".localized)
        Utils.setInitialButtonProp(loginBtn, titleColor: UIColor(named: "textClr")!, font: UIFont.regularFontOfSize(15), text: "LOGIN_IN".localized)
        
        setPasswordStrength(strengthString: "PASSWORD_STRENGTH_WEAK".localized, type: "WEAK".localized, color: UIColor(named: "weakClr")!)
        
    }
    
    
    //MARK: - SET PASSWORD STRENGHT LAYOUT-
    func setPasswordStrength(strengthString : String, type : String , color : UIColor) {
        let loginStr = strengthString
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: type, withColor: color)
        passwordStrengthLbl.attributedText = attributedString
    }
    
    
}
