//
//  ErrorHandler.swift
//  eLibrary
//
//  Created by Mohit Goyal on 13/03/17.
//  Copyright © 2017 Magic Software Pvt. Ltd. All rights reserved.
//

import UIKit
import UIAlertController_Blocks

class ErrorHandler {
    
    class func displayErrorInfo(errorCode: Int) -> Void {
        let message: String = "COD:\(errorCode)"
        alertWithError(message: message)
    }
    
    class func alertDeviceOffline() {
        alertWithError(message: "ID_DEVICE_OFFLINE_MSG".localized)
    }
    
    // MARK:
    // MARK: Alert with custom message.
    class func alertWithError(message: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            let topVC: UIViewController! = UIApplication.topViewController()
            
            UIAlertController.showAlert(in: topVC,
                                        withTitle: "",
                                        message: message,
                                        cancelButtonTitle: "ID_BUTTON_LABEL_OK".localized,
                                        destructiveButtonTitle: nil,
                                        otherButtonTitles: nil,
                                        tap: {(controller, action, buttonIndex) in
                                            if (buttonIndex == controller.cancelButtonIndex) {
                                                
                                            }
            })
        }
    }
    
    class func alertWithError(message: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        let topVC: UIViewController! = UIApplication.topViewController()
        UIAlertController.showAlert(in: topVC,
                                    withTitle: "",
                                    message: message,
                                    cancelButtonTitle: "ID_BUTTON_LABEL_OK".localized,
                                    destructiveButtonTitle: nil,
                                    otherButtonTitles: nil,
                                    tap: {(controller, action, buttonIndex) in
                                        if (buttonIndex == controller.cancelButtonIndex) {
                                            blockCompletedWithStatus(true)
                                        }
        })
    }
    
    class func decisionAlertWith(message: String, blockCompletedWithStatus: @escaping blockCompletedWithStatus) {
        let topVC: UIViewController! = UIApplication.topViewController()
        UIAlertController.showAlert(in: topVC,
                                    withTitle: "",
                                    message: message,
                                    cancelButtonTitle: "ID_BUTTON_LABEL_YES".localized,
                                    destructiveButtonTitle: "ID_BUTTON_LABEL_NO".localized,
                                    otherButtonTitles: nil,
                                    tap: {(controller, action, buttonIndex) in
                                        if (buttonIndex == controller.cancelButtonIndex) {
                                            blockCompletedWithStatus(true)
                                        }
                                        else if (buttonIndex == controller.destructiveButtonIndex) {
                                            blockCompletedWithStatus(false)
                                        }
        })
    }
}
