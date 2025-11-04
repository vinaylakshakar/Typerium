//
//  TableCell.swift
//  CollectionViewPOC
//
//  Created by Admin on 07/03/20.
//  Copyright © 2020 Mohit Kumar. All rights reserved.
//

import UIKit

class HomeLeftMenuCell: UITableViewCell {

    @IBOutlet weak var viewContent: UIView!
    @IBOutlet weak var lblTabName: UILabel!
    @IBOutlet weak var imgArrow: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
