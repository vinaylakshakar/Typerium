//
//  UILabelExtension.swift
//  Typerium
//
//  Created by Admin on 23/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension UILabel {
    func UILableTextShadow(color: UIColor, opacity : CGFloat, shadowColor : UIColor, shadowBlurRadius : CGFloat){
        self.textColor = color
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize(width: 1, height: 1)
        self.layer.rasterizationScale = UIScreen.main.scale
        self.layer.shadowRadius = (shadowBlurRadius * 10)
        self.layer.shadowOpacity = Float(opacity)
        self.layer.shadowColor = shadowColor.cgColor
    }
    
    
    public static func estimatedSize(_ text: String, targetSize: CGSize = .zero) -> CGSize {
        let label = UILabel(frame: .zero)
        label.numberOfLines = 0
        label.text = text
        return label.sizeThatFits(targetSize)
    }
    
    func addCharacterSpacing(kernValue: Double = 2) {
        if let labelText = text, labelText.count > 0 {
            let attributedString = NSMutableAttributedString(string: labelText)
            attributedString.addAttribute(NSAttributedString.Key.kern, value: kernValue, range: NSRange(location: 0, length: attributedString.length - 1))
            attributedText = attributedString
        }
    }
    
}
