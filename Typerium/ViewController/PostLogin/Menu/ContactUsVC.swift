//
//  ContactUsVC.swift
//  Typerium
//
//  Created by Admin on 31/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ContactUsVC: BaseVC {
    @IBOutlet weak var subject: TPTextField!
    @IBOutlet weak var textview: UITextView!
    @IBOutlet weak var contactUsLbl: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var textViewBg : TPGradientView!
    
    var contactUsVM: ContactUsViewModel = ContactUsViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        
        initialSetup()
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        setBackButton()
        
        textview.delegate = self
        if textview.text.isEmpty {
            textViewBg.backgroundColor = UIColor(named: "gray")
            messageLabel.isHidden = true
            textview.text = "MESSAGE".localized
            textview.textColor = .lightText
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    @IBAction func saveBtnPressed(_ sender: UIButton) {
        self.view.endEditing(true)
        
        guard let subject = subject.textfield.text, !subject.isEmpty else {
            _APP_ALERT.popAlert(self, message: "ID_ENTER_SUBJECT".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        contactUsVM.subject = subject
        
        guard let message = textview.text, !message.isEmpty else {
            _APP_ALERT.popAlert(self, message: "ID_ENTER_MESSAGE".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        contactUsVM.message = message
        
        Utils.showLoader()
        contactUsVM.saveInfo { (isSuccess) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                
                guard isSuccess else {
                    _APP_ALERT.popAlert(self, message: "ID_NETWORK_ISSUE_MESSAGE".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
                    return
                }
                
                //Reset text
                self.subject.textfield.text = ""
                self.textview.text = ""
                
                _APP_ALERT.popAlert(self, message: "ID_HELP_INFO_SAVED".localized, messageType: .success, alertScreenType: .WithLargeTitleTextNavigation)
            }
        }
    }
}

private extension ContactUsVC{
    func initialSetup() {
        textview.leftSpace()
        let loginStr = "CONTACT_US".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "US".localized, withColor: UIColor(named: "textClr")!)
        contactUsLbl.attributedText = attributedString
        
        subject.setTextfield(placeholderText: "SUBJECT".localized, floatingLabel: "SUBJECT".localized, textfieldType: TextFieldTypeInfo.EMAIL_ID)
    }
}

extension ContactUsVC : UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "MESSAGE".localized {
            textView.text = nil
            textView.textColor = UIColor(named: "textClr")
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        textViewBg.backgroundColor = UIColor(named: "BlueBackClr")
        messageLabel.isHidden = false
        textView.textColor = UIColor(named: "textClr")
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "MESSAGE".localized
            textViewBg.backgroundColor = UIColor(named: "gray")
            messageLabel.isHidden = true
            textView.textColor = .lightText
        }
    }
}
