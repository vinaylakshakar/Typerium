//
//  LogInVC.swift
//  Typerium
//
//  Created by AppRinger on 18/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import AuthenticationServices

class LogInVC: BaseVC {
    //MARK: - IBOutlet -
    @IBOutlet weak var viewEmail: TPTextField!
    @IBOutlet weak var viewPassword: TPTextField!
    @IBOutlet weak var rememberMeLlb: UILabel!
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var createAccountBtn: UIButton!
    @IBOutlet weak var forgetPasswordBtn: UIButton!
    @IBOutlet weak var viewAppleLogin: UIView!
    @IBOutlet weak var viewAppleLoginHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var facebookLoginLbl: UILabel!
    @IBOutlet weak var googleLbl: UILabel!
    @IBOutlet weak var appleLbl: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        let button = UIBarButtonItem(image: UIImage(named: "cross_blue"), style: .plain, target: self, action: #selector(crossAction))
        self.navigationItem.leftBarButtonItem = button
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        customiseNavigationToLargeTitle()
        setLargeNavTitle(mainString: "ID_LOGIN_LABEL".localized, subString: "ID_IN_LABEL".localized)
    }
    
    /* remove labe from large navigation bar title so that it will not come over default tiltle of the view **/
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeFromNavigationBar()
        //self.navigationController?.navigationBar.prefersLargeTitles = false
    }
    
    @objc func crossAction() {
        AppLaunch.presentWalkThrough()
    }
}
//MARK: - Private Functions -
private extension LogInVC {
    func initialSetup() {
        /*
        let loginStr = "ID_LOGIN_LABEL".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "ID_IN_LABEL".localized, withColor: UIColor(named: "textClr")!)
        
        lblLogin.attributedText = attributedString
 */
        
        viewEmail.setTextfield(placeholderText: "EMAIL_OR_USERNAME_LABEL".localized, floatingLabel: "EMAIL_OR_USERNAME_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID, normalImageStr: "check")
        viewPassword.setTextfield(placeholderText: "PASSWORD_LABEL".localized, floatingLabel: "PASSWORD_FLOATING_LABEL".localized, textfieldType: TextFieldTypeInfo.SECURE_TEXT, normalImageStr: "closeEye", selectedImageStr: "openEye")
        Utils.setInitialLabelProp(rememberMeLlb, textColor: .lightGray, font: UIFont.regularFontOfSize(12), text: "REMEMBER_ME_LABEL".localized)
        
        Utils.setInitialLabelProp(facebookLoginLbl, textColor: .white, font: UIFont.boldFontOfSize(19.0), text: "CONTINUE_WITH_FACEBOOK".localized)
        Utils.setInitialLabelProp(googleLbl, textColor: .white, font: UIFont.boldFontOfSize(19.0), text: "LOGIN_WITH_GOOGLE".localized)
        Utils.setInitialLabelProp(appleLbl, textColor: .black, font: UIFont.boldFontOfSize(19.0), text: "CONTINUE_WITH_APPLE".localized)
        
        Utils.setInitialButtonProp(loginBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "LOGIN_IN".localized)
        
        Utils.setInitialButtonProp(createAccountBtn, titleColor: UIColor(named: "textClr")!, font: UIFont.regularFontOfSize(15), text: "CREATE_ACCOUNT".localized)
        
        Utils.setInitialButtonProp(forgetPasswordBtn, titleColor: UIColor(named: "textClr")!, font: UIFont.regularFontOfSize(12), text: "FORGOT_PASSWORD".localized)
        
        if #available(iOS 13.0, *) {
            viewAppleLoginHeightConstraint.constant = 48.0
            viewAppleLoginHeightConstraint.priority = .required
        } else {
            viewAppleLoginHeightConstraint.constant = 0.0
            viewAppleLoginHeightConstraint.priority = .required
        }
    }
}


//MARK: - IBAction -
extension LogInVC {
    @IBAction func loginBtnPressed(_ sender: UIButton) {
        view.endEditing(true)
        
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
        
        guard let password = viewPassword.textfield.text, password.trimmingCharacters(in: .whitespaces).count > 0 else {
            viewPassword.setErrorState()
            _APP_ALERT.popAlert(self, message: "ENTER_PASSWORD".localized,messageType: .error,alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        
        loginBtn.alpha = 1.0
        
        Utils.showLoader()
        let loginVM = LoginViewModel(email: email, password: password)
        loginVM.tryLogin { (isSuccess, messageStr) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                guard isSuccess else {
                    _APP_ALERT.popAlert(self, message: messageStr, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
                    self.loginBtn.alpha = 0.7
                    return
                }
                
                AppLaunch.presentPostLogin(vc: self)
            }
        }
    }
    
    @IBAction func forgotPasswordBtnPressed(_ sender: UIButton) {
        let forgotVC = self.storyboard?.instantiateViewController(withIdentifier: "ForgotPasswordVC")  as! ForgotPasswordVC
        self.navigationController?.pushViewController(forgotVC, animated: true)
    }
    
    @IBAction func createUserBtnPressed(_ sender: UIButton) {
        let register = self.storyboard?.instantiateViewController(withIdentifier: "GetStartedVC")  as! GetStartedVC
        self.navigationController?.pushViewController(register, animated: true)
        
    }
    
    @IBAction func loginWithFacebookBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.facebookLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func loginWithGoogleBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.googleLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func appleBtnPressed(_ sender: UIButton) {
        _APP_MANAGER.signInWithAppleButtonPressed(vc: self)
    }
}
//MARK: - UIScrollViewDelegate -
extension LogInVC : UIScrollViewDelegate{
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard  let navBar = self.navigationController?.navigationBar else {
            return
        }
        if navBar.bounds.height > 44 + 10 {
            self.title = ""
            setLargeNavTitle(mainString: "ID_LOGIN_LABEL".localized, subString: "ID_IN_LABEL".localized)
        }else {
            self.title = "ID_LOGIN_LABEL".localized
            self.removeFromNavigationBar()
            
        }
    }
}
