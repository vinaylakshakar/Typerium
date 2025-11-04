//
//  FrameInfoModel.swift
//  Typerium
//
//  Created by Mohit Kumar on 08/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON

struct FrameInfoModel: Codable {
    let x: Double!
    let y: Double!
    let w: Double!
    let h: Double!
}

extension FrameInfoModel {
    init(withDictionary dictionary: [String: Any]?) {
        guard let dictionary = dictionary else { fatalError("not a valid data") }
        let json = JSON(dictionary)
        
        self.x = json["x"].double ?? 0
        self.y = json["y"].double ?? 0
        self.w = json["w"].double ?? 200
        self.h = json["h"].double ?? 200
    }
    
    static func create(x: Double, y: Double, w: Double, h: Double, scaleFactor: Double) -> FrameInfoModel {
        guard let frameInfoModel = FrameInfoModel(x: x, y: y, w: w, h: h, s: scaleFactor) else {
            fatalError("Error in creating FrameInfoModel")
        }
        
        return frameInfoModel
    }
}

extension FrameInfoModel {
    init?(x: Double, y: Double, w: Double, h: Double, s: Double) {
        self.x = x/s
        self.y = y/s
        self.w = w/s
        self.h = h/s
    }
    
    func createDic() -> [String: Any]? {
        guard let dic = self.dictionary else {
            return nil
        }
        
        return dic
    }
    
    func getRect() -> CGRect {
        return CGRect(x: self.x, y: self.y, width: self.w, height: self.h)
    }
}
