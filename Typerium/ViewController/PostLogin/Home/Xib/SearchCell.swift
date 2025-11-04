//
//  SearchCell.swift
//  Typerium
//
//  Created by Admin on 08/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class SearchCell: UITableViewCell {
    @IBOutlet weak var gradientView: TPGradientView!
    @IBOutlet weak var searchTextField: UITextField!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        searchTextField.attributedPlaceholder = NSAttributedString(string: "Search...",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
//        self.gradientView.layer.sublayers = self.gradientView.layer.sublayers?.filter { theLayer in
//                     !theLayer.isKind(of: CAGradientLayer.classForCoder())
//               }
        gradientView.backgroundColor = UIColor(named: "gray")
//        gradientView.setGradientBackground(colorTop: .white, colorBottom: UIColor(named: "textFieldBackClr")!)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
        
    }
    
}
