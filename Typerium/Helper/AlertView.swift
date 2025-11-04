//
//  AlertView.swift
//  Typerium
//
//  Created by Admin on 09/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class AlertView: NSObject {
    static let shared = AlertView()
    
    let alertView = UINib(nibName: "ToastView", bundle: Bundle.main).instantiate(withOwner: nil, options: nil)[0] as! ToastView
    
    func popAlert(_ vc: UIViewController? = nil, message: String, messageType: MessageType, alertScreenType: AlertScreenType = .None, alertType: AlertType = .None, progressString: String? = nil) {
        var viewController: UIViewController!
        if vc != nil {
            viewController = vc
        } else {
            viewController = UIApplication.topViewController()
        }
        
        alertView.messageImage.image = messageType == .error ? UIImage(named: "error") : UIImage(named: "success")
        alertView.gradientView.backgroundColor = messageType == .error ? UIColor(named: "orange") : UIColor(named: "BlueBackClr")
        
        switch alertType {
        case .progress:
            alertView.crossBtn.isHidden = false
            alertView.crossBtn.setImage(nil, for: .normal)
            alertView.crossBtn.setTitle(progressString ?? "", for: .normal)
            alertView.crossBtn.setTitleColor(UIColor(named: "textClr"), for: .normal)
            alertView.lbl2.isHidden = false
            alertView.lbl2.text = "Please wait..."
        default:
            alertView.lbl2.isHidden = messageType == .success
            alertView.crossBtn.isHidden = messageType == .success
        }
        
        alertView.crossBtn.addTarget(self, action: #selector(removeAlertFromSuperView(sender :)), for: .touchUpInside)
        alertView.lbl1.text = message
        alertView.frame = CGRect(x: 20, y: -200, width: viewController.view.frame.size.width - 40, height: 74)
        alertView.layoutSubviews()
        alertView.lbl1.layoutIfNeeded()
        alertView.lbl2.layoutIfNeeded()
        alertView.layoutIfNeeded()
        alertView.frame = CGRect(x: 20, y: -200, width: viewController.view.frame.size.width - 40, height: 74)
        viewController.view.addSubview(alertView)
        UIView.animate(withDuration: 0.3, delay: 0.0, options: UIView.AnimationOptions(), animations: { () -> Void in
            switch alertScreenType{
            case .WithLargeTitleTextNavigation:
                self.alertView.frame.origin.y = 0
            case .WithNormalNaigation:
                self.alertView.frame.origin.y = 0
            case .WithoutNavigation:
                self.alertView.frame.origin.y = 60
            case .ProfileAlert:
                self.alertView.frame.origin.y = 100
            case .None:
                self.alertView.frame.origin.y = 0
            }
        }, completion: { (b) -> Void in
            delay(2.0) {
                UIView.animate(withDuration: 0.15, delay: 0.0, options: UIView.AnimationOptions(), animations: { () -> Void in
                    self.alertView.frame.origin.y = -200}, completion:nil)
                self.alertView.removeFromSuperview()
            }
        })
    }
    
    @objc func removeAlertFromSuperView(sender : UIButton ) {
        self.alertView.removeFromSuperview()
    }
}
