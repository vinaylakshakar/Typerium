//
//  ShadowEffectCell.swift
//  Typerium
//
//  Created by Admin on 07/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ShadowEffectCell: UICollectionViewCell {
    @IBOutlet weak var selectedColorView: UIView!
//    @IBOutlet weak var shadowColorLabel: UILabel!
    @IBOutlet weak var opecityLabel: UILabel!
    @IBOutlet weak var blurLabel: UILabel!
    @IBOutlet weak var shadowColorBtn: UIButton!
    @IBOutlet weak var shadowOpecitySlider: UISlider!
    @IBOutlet weak var shadowBlurSlider: UISlider!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpFont()
        shadowOpecitySlider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
        shadowBlurSlider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
    }

    func setUpFont() {
//        Utils.setInitialLabelProp(shadowColorLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "SHADOW_COLOR".localized)
        Utils.setInitialLabelProp(opecityLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "OPACITY".localized)
        Utils.setInitialLabelProp(blurLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "BLUR".localized)
    }
    
}
