//
//  GradientEffectCell.swift
//  Typerium
//
//  Created by Admin on 07/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class GradientEffectCell: UICollectionViewCell {
    @IBOutlet weak var selectedColorView: UIView!
    @IBOutlet weak var slider: UISlider!
//    @IBOutlet weak var startColorLabel: UILabel!
//    @IBOutlet weak var endColorLabel: UILabel!
    @IBOutlet weak var directionLabel: UILabel!
    @IBOutlet weak var startColorBtn: UIButton!
    @IBOutlet weak var endColorBtn: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpFont()
        slider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
    }
    
    func setUpFont() {
//        Utils.setInitialLabelProp(startColorLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "START_COLOR".localized)
//        Utils.setInitialLabelProp(endColorLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "END_COLOR".localized)
        Utils.setInitialLabelProp(directionLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "DIRECTION".localized)
    }

}
