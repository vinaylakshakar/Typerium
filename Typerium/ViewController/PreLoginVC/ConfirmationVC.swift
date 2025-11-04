//
//  ConfirmationVC.swift
//  Typerium
//
//  Created by Admin on 21/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ConfirmationVC: BaseVC {

    //MARK: - IBOutlet -
    @IBOutlet weak var confirmationLbl: UILabel!
    @IBOutlet weak var instructionLbl: UILabel!
    @IBOutlet weak var continueBtn: UIButton!
    @IBOutlet weak var text1: UITextField!
    @IBOutlet weak var text2: UITextField!
    @IBOutlet weak var text3: UITextField!
    @IBOutlet weak var text4: UITextField!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        initialSetup()
        setBackButton()
    }

    //MARK: - IBAction -
    @IBAction func continueBtnPressed(_ sender: UIButton) {
        guard let txt1 = text1.text, !txt1.trimmingCharacters(in: .whitespaces).isEmpty,let txt2 = text2.text, !txt2.trimmingCharacters(in: .whitespaces).isEmpty,let txt3 = text3.text, !txt3.trimmingCharacters(in: .whitespaces).isEmpty, let txt4 = text4.text, !txt4.trimmingCharacters(in: .whitespaces).isEmpty else {
            _APP_ALERT.popAlert(self, message: "ENTER_OTP".localized, messageType: .success, alertScreenType: .WithLargeTitleTextNavigation)
            return
        }
        let resetVC = self.storyboard?.instantiateViewController(withIdentifier: "ResetPasswordVC")  as! ResetPasswordVC
        self.navigationController?.pushViewController(resetVC, animated: true)
    }

}

//MARK: - Private functions -
private extension ConfirmationVC{
    func initialSetup() {
        let loginStr = "ENTER_CONFIRMATION_LABEL".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "CONFIRMATION_LABEL".localized, withColor: UIColor(named: "textClr")!)
        confirmationLbl.attributedText = attributedString
        
        Utils.setInitialLabelProp(instructionLbl, textColor: .white, font: UIFont.regularFontOfSize(15), text: "INSTRUCTION_LABEL".localized)
        Utils.setInitialButtonProp(continueBtn, titleColor: UIColor(named: "blackClr")!, font: UIFont.boldFontOfSize(17), text: "CONTINUE".localized)
    }
}
