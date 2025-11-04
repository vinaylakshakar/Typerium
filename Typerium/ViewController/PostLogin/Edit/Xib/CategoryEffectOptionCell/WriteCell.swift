//
//  WriteCell.swift
//  Typerium
//
//  Created by Admin on 07/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class WriteCell: UICollectionViewCell {
@IBOutlet weak var textField: UITextField!
    @IBOutlet weak var boldBtn: UIButton!
    @IBOutlet weak var italicBtn: UIButton!
    @IBOutlet weak var underLineText: UIButton!
    @IBOutlet weak var strikeThroughBtn : UIButton!
    @IBOutlet weak var leftAlign: UIButton!
    @IBOutlet weak var centerAlign: UIButton!
    @IBOutlet weak var rightAlign: UIButton!
    override func awakeFromNib() {
        super.awakeFromNib()
        setupTextField()
    }
    
    func setupTextField() {
        textField.leftViewMode = .always
        textField.rightViewMode = .always
        textField.tintColor = UIColor.white
        let leftImgaeHolderView = UIView(frame: CGRect(x: 0, y: 0, width: 37.9, height: 13.3))
        textField.leftView = leftImgaeHolderView
        let rightHolderView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20.3))
        let rightBtn = UIButton(frame: CGRect(x: 12.3, y: 0, width: 20.3, height: 20.3))
        rightBtn.setImage(UIImage(named: "dropDown"), for: .normal)
        textField.rightView = rightHolderView
        textField.rightView?.addSubview(rightBtn)
    }

}
