//
//  DateExtended.swift
//  Moto Auksjon
//
//  Created by Mohit Goyal on 19/07/18.
//  Copyright © 2018 Mohit Goyal. All rights reserved.
//

import Foundation

extension Date {
    func toMillis() -> Int64! {
        return Int64(self.timeIntervalSince1970 * 1000)
    }
}
