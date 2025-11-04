//
//  SignUpVC.swift
//  Typerium
//
//  Created by Admin on 26/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class SignUpVC: BaseVC {
    
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var viewPassword: TPTextField!
    @IBOutlet weak var facebookLoginLbl: UILabel!
    @IBOutlet weak var alreadyRegisterLbl: UILabel!
    @IBOutlet weak var termLbl: UILabel!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var getStartedBtn: UIButton!
    @IBOutlet weak var googleLbl: UILabel!
    @IBOutlet weak var viewAppleLogin: UIView!
    @IBOutlet weak var viewAppleLoginHeightConstraint: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
    }
    
    //MARK: - IBAction -
    @IBAction func loginWithFacebookBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.facebookLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func loginWithGoogleBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.googleLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func loginBtnPressed(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func getStartedBtnPressed(_ sender: UIButton) {
        /*let profileVC = UIStoryboard(name: AppStoryboard.Profile.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "UploadProfileVC")  as! UploadProfileVC
        self.navigationController?.pushViewController(profileVC, animated: true)*/
        
        let home = UIStoryboard(name: AppStoryboard.Home.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "HomeVC")  as! HomeVC
        self.navigationController?.pushViewController(home, animated: true)
    }
}

private extension SignUpVC {
    func initialSetup() {
        viewEmail.setTextfield(placeholderText: "EMAIL_LABEL".localized, floatingLabel: "EMAIL_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        viewPassword.setTextfield(placeholderText: "PASSWORD".localized, floatingLabel: "PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        Utils.setInitialLabelProp(alreadyRegisterLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "ALREADY_REGISTERED".localized)
        
        Utils.setInitialLabelProp(termLbl, textColor: .lightGray, font: UIFont.regularFontOfSize(12), text: "TERMS_PRIVACY".localized)
        
        Utils.setInitialLabelProp(facebookLoginLbl, textColor: .white, font: UIFont.boldFontOfSize(17), text: "CONTINUE_WITH_FACEBOOK".localized)
        Utils.setInitialLabelProp(googleLbl, textColor: .white, font: UIFont.boldFontOfSize(17), text: "LOGIN_WITH_GOOGLE".localized)
        
        Utils.setInitialButtonProp(getStartedBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "GET_STARTED".localized)
        
        Utils.setInitialButtonProp(loginBtn, titleColor: UIColor(named: "textClr")!, font: UIFont.regularFontOfSize(15), text: "LOGIN_IN".localized)
        
        if #available(iOS 13.0, *) {
            viewAppleLoginHeightConstraint.constant = 48.0
            viewAppleLoginHeightConstraint.priority = .required
            //_APP_MANAGER.setupLoginWithAppleButton(containerView: viewAppleLogin)
        }
        else {
            viewAppleLoginHeightConstraint.constant = 0.0
            viewAppleLoginHeightConstraint.priority = .required
        }
        
    }
}
