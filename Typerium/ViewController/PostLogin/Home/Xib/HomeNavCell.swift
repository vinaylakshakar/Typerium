//
//  HomeNavCell.swift
//  Typerium
//
//  Created by Admin on 08/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class HomeNavCell: UICollectionViewCell {

    @IBOutlet weak var lbl1: UILabel!
    @IBOutlet weak var lbl2: UILabel!
    @IBOutlet weak var lbl3: UILabel!
    @IBOutlet weak var gradientImage: UIImageView!
    @IBOutlet weak var searchBtn: UIButton!
    @IBOutlet weak var hideSearchBtn: UIButton!
    @IBOutlet weak var searchView: UIView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var menuBtn: UIButton!
    @IBOutlet weak var profileImage: UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func setLabelValue(first: String, second: String, third: String) {
        Utils.setInitialLabelProp(lbl1, textColor: .white, font: UIFont.boldFontOfSize(22), text: first.localized)
        Utils.setInitialLabelProp(lbl2, textColor: UIColor(named: "textClr")!, font: UIFont.boldFontOfSize(22), text: second.localized)
        Utils.setInitialLabelProp(lbl3, textColor: .white, font: UIFont.regularFontOfSize(15), text: third.localized)
        gradientImage.image = UIImage(named: "divider")//Utils.getGradientColor()
        
        searchTextField.attributedPlaceholder = NSAttributedString(string: "Search...",
        attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])

    }

}
