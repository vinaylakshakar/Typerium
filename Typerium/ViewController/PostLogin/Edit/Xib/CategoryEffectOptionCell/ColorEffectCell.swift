//
//  ColorEffectCell.swift
//  Typerium
//
//  Created by Admin on 07/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ColorEffectCell: UICollectionViewCell {
    @IBOutlet weak var selectedColorView: UIView!
        @IBOutlet weak var slider: UISlider!
//    @IBOutlet weak var changeColorLabel: UILabel!
    @IBOutlet weak var opecityLabel: UILabel!
    @IBOutlet weak var colorBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpFont()
        slider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
    }

    func setUpFont() {
//        Utils.setInitialLabelProp(changeColorLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "CHANGE_COLOR".localized)
        Utils.setInitialLabelProp(opecityLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "OPACITY".localized)
    }
}
