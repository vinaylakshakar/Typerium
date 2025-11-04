//
//  CGRectExtended.swift
//  Typerium
//
//  Created by Mohit Kumar on 15/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension CGRect {
    func scaleRect(scaleFactor: CGFloat) -> CGRect {
        return CGRect(x: self.minX * scaleFactor, y: self.minY * scaleFactor, width: self.width * scaleFactor, height: self.height * scaleFactor)
    }
}
