//
//  EditDataViewModel.swift
//  Typerium
//
//  Created by Admin on 02/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class EditDataViewModel: NSObject {
    let editCategory = [["BACKGROUND".localized, "background"], ["TEXT".localized, "text"] , ["SHAPES".localized, "shapes"], ["EFFECTS".localized, "effects"]]
    let background = ["COLOR","BACKGROUNDS","STOCK","CAMERA"]
    let text : [String] = ["STYLES","WRITE","COLOR","SHADOW","GRADIENT"]
    let shapes : [String] = ["SHAPES","COLOR","SHADOW","GRADIENT"]
    let effects : [String] = ["EFFECTS", "ADJUSTMENTS"]
    
    var categoryData : [String : [String]] = [:]
    
    override init() {
        super.init()
        categoryData = ["BACKGROUND".localized: background, "TEXT".localized: text, "SHAPES".localized: shapes,  "EFFECTS".localized: effects]
    }
    
}
