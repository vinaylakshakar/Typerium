//
//  GlobalSettings.swift
//  Typerium
//
//  Created by Mohit Kumar on 30/08/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation

#if DEVELOPMENT
let _KEYCHAIN_DEVICE_UNIQUE_ID = "TyeriumDevAppDeviceUniqueId"
#else
let _KEYCHAIN_DEVICE_UNIQUE_ID = "TyeriumAppDeviceUniqueId"
#endif
