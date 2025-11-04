//
//  EncodableExtended.swift
//  HelpingHand
//
//  Created by Mohit Goyal on 28/09/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import Foundation

extension Encodable {
  var dictionary: [String: Any]? {
    guard let data = try? JSONEncoder().encode(self) else { return nil }
    return (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)).flatMap { $0 as? [String: Any] }
  }
}
