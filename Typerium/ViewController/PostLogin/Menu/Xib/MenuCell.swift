//
//  MenuCell.swift
//  Typerium
//
//  Created by Admin on 19/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class MenuCell: UITableViewCell {
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var icon: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
