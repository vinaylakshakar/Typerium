//
//  NSDataExtended.swift
//  eLibrary
//
//  Created by Mohit Goyal on 08/03/17.
//  Copyright © 2017 Magic Software Pvt. Ltd. All rights reserved.
//

import Foundation

extension Data {
    func isValid() -> Bool {
        let val: Data? = self
        
        if val != nil {
            if !(self.isEmpty) {
                return true
            }
            else {
                return false
            }
        }
        else {
            return false
        }
    }
}
