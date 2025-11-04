//
//  TextViewCell.swift
//  Typerium
//
//  Created by Admin on 07/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol TextViewCellDelegate {
    func getTextViewVal(str : String)
}

extension TextViewCellDelegate {
    func getTextViewVal(str : String) { }
}

class TextViewCell: UITableViewCell {
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var textViewBg : TPGradientView!
    @IBOutlet weak var descriptionLabel : UILabel!
    
    var delegate : TextViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        textView.leftSpace()
        textView.delegate = self
        if textView.text.isEmpty{
            textViewBg.backgroundColor = UIColor(named: "gray")
            descriptionLabel.isHidden = true
            textView.text = "DESCRIPTION".localized
            textView.textColor = .lightText
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}

extension TextViewCell : UITextViewDelegate{
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "DESCRIPTION".localized {
            textView.text = nil
            textView.textColor = .white
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        let numberOfChars = newText.count
        return numberOfChars <= 200    // 10 Limit Value
    }
    
    func textViewDidChange(_ textView: UITextView) {
        textViewBg.backgroundColor = UIColor(named: "BlueBackClr")
        descriptionLabel.isHidden = false
        textView.textColor = .white//UIColor(named: "textClr")
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "DESCRIPTION".localized
            textViewBg.backgroundColor = UIColor(named: "gray")
            descriptionLabel.isHidden = true
            textView.textColor = .lightText
        }
        
        textView.textColor = UIColor(named: "textClr")
        delegate?.getTextViewVal(str: textView.text)
    }
}
