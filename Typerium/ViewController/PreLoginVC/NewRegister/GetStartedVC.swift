//
//  GetStartedVC.swift
//  Typerium
//
//  Created by Admin on 25/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class GetStartedVC: BaseVC {
    @IBOutlet weak var viewAppleLogin: UIView!
    @IBOutlet weak var viewAppleLoginHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var googleLbl: UILabel!
    @IBOutlet weak var facebookLoginLbl: UILabel!
    @IBOutlet weak var emailLoginLbl: UILabel!
    @IBOutlet weak var instructionLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var appleLbl: UILabel!
    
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
    
    //MARK:-IBAction-
    @IBAction func goToLoginScreen(_ sender: AnyObject) {
        if self.navigationController?.viewControllers.count ?? 0 > 1 {
            self.navigationController?.popViewController(animated: true)
        } else {
            AppLaunch.presentWalkThrough()
        }
    }
    
    @IBAction func registerWithFacebookBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.facebookLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func registerWithGoogleBtnPressed(_ sender: AnyObject) {
        _APP_MANAGER.googleLoginBtnPressedOn(vc: self)
    }
    
    @IBAction func appleBtnPressed(_ sender: UIButton) {
        _APP_MANAGER.signInWithAppleButtonPressed(vc: self)
    }
    
    @IBAction func registerWithEmailBtnPressed(_ sender: AnyObject) {
        let register = self.storyboard?.instantiateViewController(withIdentifier: "RegisterAsNormalVC")  as! RegisterAsNormalVC
        self.navigationController?.pushViewController(register, animated: true)
    }
    
}

private extension GetStartedVC{
    func initialSetup() {
        let titleString = "SIGN_UP".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: titleString)
        attributedString.setColorForText(textForAttribute: titleString, withColor: .white)
        attributedString.setColorForText(textForAttribute: "UP".localized, withColor: UIColor(named: "textClr")!)
        
        titleLbl.attributedText = attributedString
        
        Utils.setInitialLabelProp(instructionLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "NEW_INSTRUCTION_LABEL".localized)
        
        Utils.setInitialLabelProp(facebookLoginLbl, textColor: .white, font: UIFont.boldFontOfSize(19.0), text: "CONTINUE_WITH_FACEBOOK".localized)
        Utils.setInitialLabelProp(googleLbl, textColor: .white, font: UIFont.boldFontOfSize(19.0), text: "LOGIN_WITH_GOOGLE".localized)
        Utils.setInitialLabelProp(emailLoginLbl, textColor: .black, font: UIFont.boldFontOfSize(19.0), text: "CONTINUE_WITH_Email".localized)
        Utils.setInitialLabelProp(appleLbl, textColor: .black, font: UIFont.boldFontOfSize(19.0), text: "CONTINUE_WITH_APPLE".localized)
        
        if #available(iOS 13.0, *) {
            viewAppleLoginHeightConstraint.constant = 48.0
            viewAppleLoginHeightConstraint.priority = .required
        }
        else {
            viewAppleLoginHeightConstraint.constant = 0.0
            viewAppleLoginHeightConstraint.priority = .required
        }
    }
}
