//
//  StringExtended.swift
//  LookrStylist
//
//  Created by Mohit Goyal on 08/03/17.
//  Copyright © 2017 Magic Software Pvt. Ltd. All rights reserved.
//

import Foundation
import UIKit

extension String {
    
    var localized: String {
        //they don’t deserve comments
        return NSLocalizedString(self, comment: "")
    }
    
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailTest = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailTest.evaluate(with: self)
    }
    
    //    func isSpecialCharExists() -> Bool {
    //        let specialCharTest = NSPredicate(format:"SELF MATCHES %@", _PASSWORD_SPECIAL_CHARACTER_REGX)
    //        return specialCharTest.evaluate(with: self)
    //    }
    
    func checkUsername() -> Bool {
        let usernameRegx = "[a-zA-Z0-9.]"
        let usernameTest = NSPredicate(format:"SELF MATCHES %@", usernameRegx)
        return usernameTest.evaluate(with: self)
    }
    
    func checkColorString() -> Bool {
        let colorRegx = "[a-fA-F0-9]{6}"
        let colorTest = NSPredicate(format:"SELF MATCHES %@", colorRegx)
        return colorTest.evaluate(with: self)
    }
    
    func isStringValid() -> Bool {
        let val: String? = self
        if let _ = val {
            if self.count > 0 {
                if self.caseInsensitiveCompare("null") == .orderedSame || self.caseInsensitiveCompare("(null))") == .orderedSame {
                    return false
                }
                else {
                    return true
                }
            }
            else {
                return false
            }
        }
        else {
            return false
        }
    }
    
    func toBase64() -> String {
        return Data(self.utf8).base64EncodedString()
    }
    
    func getStringSizeForFont(font: UIFont) -> CGSize {
        let fontAttributes = [NSAttributedString.Key.font: font]
        let size = (self as NSString).size(withAttributes: fontAttributes)
        return size
    }
}

extension UILabel{
    func lineSpacing(with value: CGFloat){
        let attributedString = NSMutableAttributedString(string: self.text?.capitalized ?? "")

        // *** Create instance of `NSMutableParagraphStyle`
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = NSTextAlignment.center

        // *** set LineSpacing property in points ***
        paragraphStyle.lineSpacing = value // Whatever line spacing you want in points

        // *** Apply attribute to string ***
        attributedString.addAttribute(NSAttributedString.Key.paragraphStyle, value:paragraphStyle, range:NSMakeRange(0, attributedString.length))

        // *** Set Attributed String to your label ***
        self.attributedText = attributedString
    }
}
