//
//  LayoutCell.swift
//  Typerium
//
//  Created by Admin on 11/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SDWebImage

class LayoutCell: UICollectionViewCell {
    @IBOutlet weak var imgLayout: UIImageView!
    @IBOutlet weak var title: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setTheme()
    }
    
    private func setTheme() {
        Utils.setInitialLabelProp(title, textColor: .white, font: UIFont.regularFontOfSize(13.0))
    }
    
    func setCell(layoutInfoVM: LayoutInfoViewModel) {
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: layoutInfoVM.displayName)
        attributedString.setColorForText(textForAttribute: layoutInfoVM.displayName, withColor: .white)
        attributedString.setColorForText(textForAttribute: layoutInfoVM.subString, withColor: UIColor(named: "textClr")!)
        title.attributedText = attributedString
        
        imgLayout.image = nil
        if layoutInfoVM.imageUrl.count > 0 {
            imgLayout.sd_setImage(with: URL(string: layoutInfoVM.imageUrl), completed: nil)
        }
        imgLayout.contentMode = .scaleAspectFit
    }
}
