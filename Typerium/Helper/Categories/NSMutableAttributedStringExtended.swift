//
//  NSMutableAttributedStringExtended.swift
//  LookrStylist
//
//  Created by Mohit Goyal on 04/09/18.
//  Copyright © 2018 Mohit Goyal. All rights reserved.
//

import UIKit

extension NSMutableAttributedString {
    
    func setColorForText(textForAttribute: String, withColor color: UIColor) {
        let range: NSRange = self.mutableString.range(of: textForAttribute, options: .caseInsensitive)
        
        // Swift 4.1 and below
        self.addAttribute(NSAttributedString.Key.foregroundColor, value: color, range: range)
    }
    
}
