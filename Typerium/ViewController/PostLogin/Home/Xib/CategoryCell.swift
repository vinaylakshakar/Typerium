//
//  CategoryCell.swift
//  Typerium
//
//  Created by Admin on 08/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class CategoryCell: UITableViewCell {
    @IBOutlet weak var gradientImage: UIImageView!
    @IBOutlet weak var tickImage: UIImageView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var cellImage: UIImageView!
    @IBOutlet weak var imageWidth: NSLayoutConstraint!
    @IBOutlet weak var titleLeading: NSLayoutConstraint!
    @IBOutlet weak var proView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
