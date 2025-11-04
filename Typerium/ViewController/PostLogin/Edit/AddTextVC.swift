//
//  AddTextVC.swift
//  Typerium
//
//  Created by Admin on 30/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol AddTextVCDelegate {
    func getAddedText(textString : String)
}

class AddTextVC: UIViewController {
    @IBOutlet weak var textView : UITextView!
    var templateType: TemplateEnum!
    
    var textString : String = ""
    var delegate : AddTextVCDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if !textString.isEmpty{
            textView.text = textString
            textView.textColor = .lightGray
        }
        textView.returnKeyType = templateType == .writeTemplate ? .default : .done
        textView.becomeFirstResponder()
    }
    
    @IBAction func backAction(sender : UIButton){
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func doneAction(sender : UIButton){
        guard let text = textView.text else {
            self.dismiss(animated: true, completion: nil)
            return
        }
        self.delegate?.getAddedText(textString: text)
        self.dismiss(animated: true, completion: nil)
    }
    
}

extension AddTextVC : UITextViewDelegate{
    func textViewDidBeginEditing(_ textView: UITextView) {
        if let text = textView.text, text == "EDIT_PLACEHOLDER".localized {
            textView.text = nil
            textView.textColor = UIColor.white
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "EDIT_PLACEHOLDER".localized
            textView.textColor = UIColor.lightGray
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        if(text == "\n" && templateType != .writeTemplate)
        {
            
            view.endEditing(true)
            guard let text = textView.text else {
                self.dismiss(animated: true, completion: nil)
                return false
            }
            self.delegate?.getAddedText(textString: text)
            self.dismiss(animated: true, completion: nil)
            return false
        }
        else
        {
            let stringVal = textView.text + text
            return stringVal.count <= 120
        }
    }
}
