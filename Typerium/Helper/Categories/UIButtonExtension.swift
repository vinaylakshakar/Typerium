//
//  UIButtonExtension.swift
//  Typerium
//
//  Created by Admin on 25/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension UIButton {
    func setSpinner(_ visible:Bool) {
        if visible {
            let spinner = UIImageView(image: UIImage(named: "spinner"))
            spinner.tag = 1234
            let frame = self.frame.inset(by: self.contentEdgeInsets)
            spinner.frame = CGRect(x: 16+self.contentEdgeInsets.left, y: frame.size.height/2-10, width: 20, height: 20)
            spinner.rotate360Degrees()
            self.addSubview(spinner)
            self.setTitle(self.titleLabel?.text ?? "", for: .disabled)
            self.isEnabled = false
        } else {
            let spinner = self.viewWithTag(1234)
            spinner?.removeFromSuperview()
            self.isEnabled = true
        }
    }
}
