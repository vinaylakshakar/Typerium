//
//  F37Ginger.swift
//  Typerium
//
//  Created by Mohit Kumar on 20/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol UIFontF37Ginger {
    
    static func boldFontOfSize(_ size: Float) -> UIFont!
    
    static func boldItalicFontOfSize(_ size: Float) -> UIFont!
    
    static func lightFontOfSize(_ size: Float) -> UIFont!
    
    static func lightItalicFontOfSize(_ size: Float) -> UIFont!
    
    static func regularFontOfSize(_ size: Float) -> UIFont!
    
    static func thinFontOfSize(_ size: Float) -> UIFont!
    
    static func thinItalicFontOfSize(_ size: Float) -> UIFont!
}

extension UIFont : UIFontF37Ginger {
    
//    print("<<<<<<<<<<<<<<<<<<<<<<")
//    UIFont.familyNames.sorted().forEach({ (familyName) in
//        print(UIFont.fontNames(forFamilyName: familyName))
//    })
//    print("<<<<<<<<<<<<<<<<<<<<<<")
//
//    ["F37Ginger-ThinItalic", "F37Ginger-LightItalic", "F37Ginger-Thin", "F37Ginger-Light"]
//    ["F37Ginger-Bold"]
//    ["F37Ginger-BoldItalic"]
//    ["F37Ginger-Regular"]
    
    static func boldFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-Bold", size: makeSize(size))!
    }
    
    static func boldItalicFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-BoldItalic", size: makeSize(size))!
    }
    
    static func lightFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-Light", size: makeSize(size))!
    }
    
    static func lightItalicFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-LightItalic", size: makeSize(size))!
    }
    
    static func regularFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-Regular", size: makeSize(size))!
    }
    
    static func thinFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-Thin", size: makeSize(size))!
    }
    
    static func thinItalicFontOfSize(_ size: Float) -> UIFont! {
        return UIFont(name: "F37Ginger-ThinItalic", size: makeSize(size))!
    }
    
    class func makeSize(_ size: Float) -> CGFloat {
        return CGFloat(size)
    }
}
