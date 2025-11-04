//
//  ShapeTemplateView.swift
//  Typerium
//
//  Created by Admin on 21/07/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class ShapeTemplateView: UIView {
    @IBOutlet weak var shapeImage: UIImageView!
    @IBOutlet weak var dottedView: UIView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var dragBtn: UIButton!
    @IBOutlet weak var copyBtn: UIButton!
    @IBOutlet weak var crossBtn: UIButton!
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    func prepareForSelection(_ isSelected: Bool) {
        guard dottedView != nil else {
            return
        }
        
        self.dragBtn.isHidden = !isSelected
        self.copyBtn.isHidden = !isSelected
        self.crossBtn.isHidden = !isSelected
        
        if isSelected {
            self.dottedView.drawDottedBoarder()
        } else {
            self.dottedView.deleteDrawing()
        }
    }

}
