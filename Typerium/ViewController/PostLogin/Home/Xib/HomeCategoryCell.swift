//
//  HomeCategoryCell.swift
//  Typerium
//
//  Created by Admin on 08/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class HomeCategoryCell: UICollectionViewCell {
    @IBOutlet weak var catLabel: UILabel!
    @IBOutlet weak var catBtn: UIButton!
    override func awakeFromNib() {
        super.awakeFromNib()
        Utils.setInitialLabelProp(catLabel, textColor: .white, font: UIFont.regularFontOfSize(15), text: "POPULAR")
    }

}
