//
//  TextFieldCell.swift
//  Typerium
//
//  Created by Admin on 07/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class TextFieldCell: UITableViewCell {
    @IBOutlet weak var textField: TPTextField!
    @IBOutlet weak var userNameAvaialbelheight : NSLayoutConstraint!
    @IBOutlet weak var userNameAvaialbel: UIView!
    @IBOutlet weak var lblUserNameAvl: UILabel!
    @IBOutlet weak var imgUserNameAvl: UIImageView!
    @IBOutlet weak var userNameCountLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func setPlaceHolder(placeHolderString : String , index : Int) {
        textField.setTextfield(placeholderText: placeHolderString, floatingLabel: placeHolderString)
        
        if index == 2  {
            userNameAvaialbel.isHidden = false
            userNameAvaialbelheight.constant = 22
            userNameCountLabel.isHidden = UserInfoViewModel.username.count == 0 ? true : false
        }else{
            userNameAvaialbel.isHidden = true
            userNameAvaialbelheight.constant = 0
            userNameCountLabel.isHidden = true
        }
    }
    
}
