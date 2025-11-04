//
//  EffectAdjustmentCell.swift
//  Typerium
//
//  Created by Admin on 12/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class EffectAdjustmentCell: UICollectionViewCell {
    @IBOutlet weak var brightnessLabel: UILabel!
    @IBOutlet weak var contrast: UILabel!
    @IBOutlet weak var saturation: UILabel!
    @IBOutlet weak var colourise: UILabel!
    @IBOutlet weak var brightnessSlider: UISlider!
    @IBOutlet weak var contrastSlider: UISlider!
    @IBOutlet weak var saturationSlider: UISlider!
    @IBOutlet weak var colouriseSlider: GradientSlider!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpFont()
        brightnessSlider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
        contrastSlider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
        saturationSlider.setThumbImage(UIImage(named: "smallThumb"), for: .normal)
    }
    
    func setUpFont() {
        Utils.setInitialLabelProp(brightnessLabel, textColor: .white, font: UIFont.regularFontOfSize(12), text: "BRIGHTNESS".localized)
        Utils.setInitialLabelProp(contrast, textColor: .white, font: UIFont.regularFontOfSize(12), text: "CONTRAST".localized)
        Utils.setInitialLabelProp(saturation, textColor: .white, font: UIFont.regularFontOfSize(12), text: "SATURATION".localized)
        Utils.setInitialLabelProp(colourise, textColor: .white, font: UIFont.regularFontOfSize(12), text: "COLOURISE".localized)
    }
}
