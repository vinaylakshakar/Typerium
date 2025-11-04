//
//  CategoryVM.swift
//  Typerium
//
//  Created by Admin on 18/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

class CategoryVM: NSObject {
    var background = [CategoryModel]()
    var stock = [CategoryModel]()
    var masterCategory = [CategoryModel]()
    var selectedSegment : HomeSideMenuOption = .Layout
    
    func getCategoryAsset(success : @escaping SuccessResponse) {
        WebServices.getData(parameters: [:], endPoint: .category, success: {[weak self] (json) in
            guard let `self` = self else{return}
            let background = json["data"]["background"]
            let stock = json["data"]["stock"]
            
            for (_, element) in background {
                for (index, val) in element{
                self.background.append(CategoryModel(key: index, value: val.stringValue))
                }
            }
            self.background.insert((CategoryModel(key: "0", value: "All")), at: 0) 
            
            for (_, element) in stock {
                for (index, val) in element{
                self.stock.append(CategoryModel(key: index, value: val.stringValue))
                }
            }
            
            self.masterCategory = self.selectedSegment == .Stocks ? self.stock : self.background
            
            success(json)
        }) { (error) -> (Void) in
            _APP_ALERT.popAlert(message: error.localizedDescription, messageType: .error)
        }
    }
    
    func getNumberOfRows(selectedSegment : HomeSideMenuOption ) -> Int {
        if selectedSegment == .Background {
            return background.count 
        } else if selectedSegment == .Stocks {
            return stock.count
        }
        
        return 10
    }
    
    func itemAtIndex(index : Int, selectedSegment : HomeSideMenuOption) -> CategoryModel {
        return selectedSegment == .Background ? background[index] : stock[index]
    }
}
