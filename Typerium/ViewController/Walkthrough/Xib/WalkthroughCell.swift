//
//  WalkthroughCell.swift
//  Typerium
//
//  Created by Admin on 24/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class WalkthroughCell: UICollectionViewCell {
@IBOutlet weak var background: UIView!
    @IBOutlet weak var walkImage: UIImageView!
    @IBOutlet weak var walkTitle: UILabel!
    @IBOutlet weak var walkSubTitle: UILabel!
    @IBOutlet weak var walkDesc: UILabel!
//    @IBOutlet weak var getStartedBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

}
