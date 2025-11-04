//
//  SubscribeProFeatureVC.swift
//  Typerium
//
//  Created by Admin on 23/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import StoreKit

enum SubscriptionIdentifier: String {
    case monthly = "com.typerium.monthlysubscription"
    case yearly = "com.typerium.yearlysubscription"
    case trial = "com.typerium.trialWithMonthlysubscription"
    case yearlyTrial = "com.typerium.trialWithYearlySubscription"
    case none = "none"
}

class SubscribeProFeatureVC: BaseVC {
    @IBOutlet weak var firstSubscription: TPGradientView!
    @IBOutlet weak var secondSubscription: TPGradientView!
//    @IBOutlet weak var firstSubscriptionImage: UIImageView!
//    @IBOutlet weak var secondSubscriptionImage: UIImageView!
    @IBOutlet weak var subscriptionInfoLabel: UILabel!
    @IBOutlet weak var btnSubmit: UIButton!
    var isRootView: Bool = false
    var subscriptionVM: SubscriptionVM = SubscriptionVM()
    
    //MARK: Set of all product identifiers available to be sold.
    var iapProductIdentifiers:Set<String>!
    
    //MARK: Array of all products fetched from Appstore.
    fileprivate var iapProducts = [SKProduct]()
    
    //MARK: When purchase completes, this completion block will be called and an individual set for purchased product identifiers, restored product identifiers and failed product identifiers will be received.
    let purchaseCompletionBlock:((_ purchasedPID:Set<String>,_ restoredPID:Set<String>,_ failedPID:Set<String>)->Void) = {
        
        (purchasedPID,restoredPID,failedPID) in
        print("purchasedPID \(purchasedPID)")
        print("restoredPID \(restoredPID)")
        print("failedPID \(failedPID)")
        if  let productIdentifier = purchasedPID.first{
            Utils.showLoader()
            IAPController.shared.getAppReceipt(productIdentifier: productIdentifier, sucess: { (receiptString) in
                IAPController.shared.getreceiptString?(receiptString, SubscriptionIdentifier(rawValue: productIdentifier) ?? .monthly)
                Utils.hideLoader()
            }, failure: {
                print("receipt failed")
                Utils.hideLoader()
            })
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        clearNavigationLine()
        getAvailableSubscription()
        fetchReceipt()
        subscriptionVM.selectedSubscription = .yearly
        setTheme(subscription: .monthly)
    }
    
    func setTheme(subscription: SubscriptionIdentifier = .none) {
        if subscription == .monthly {
            firstSubscription.backgroundColor = UIColor.white.withAlphaComponent(0.5)
            secondSubscription.backgroundColor = UIColor(named: "textClr")?.withAlphaComponent(0.5)
        } else if subscription == .yearly {
            secondSubscription.backgroundColor = UIColor.white.withAlphaComponent(0.5)
            firstSubscription.backgroundColor = UIColor(named: "textClr")?.withAlphaComponent(0.5)
            
        } else {
        }
        
        if UserInfoViewModel.selectedSubscription != .none {
            btnSubmit.setTitle("ID_UPGRADE_PRO".localized, for: [])
            subscriptionInfoLabel.isHidden = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
    }
    
    @IBAction func termsAction(_ sender: UIButton) {
        let webView = UIStoryboard(name: "Menu", bundle: Bundle.main).instantiateViewController(withIdentifier: "WebViewVC") as! WebViewVC
        webView.type = .Terms_Privacy
//        webView.modalPresentationStyle = .overFullScreen
        self.present(webView, animated: true, completion: nil)
    }
    
    @IBAction func privacyAction(_ sender: UIButton) {
        let webView = UIStoryboard(name: "Menu", bundle: Bundle.main).instantiateViewController(withIdentifier: "WebViewVC") as! WebViewVC
        webView.type = .PRIVACY_POLICY
//        webView.modalPresentationStyle = .overFullScreen
        self.present(webView, animated: true, completion: nil)
    }
    
    @IBAction func restorePurchaseAction(_ sender: UIButton) {
        Utils.showLoader()
        _APP_MANAGER.checkSubscriptionStatus { (isActive) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                if !isActive{
                    AlertView.shared.popAlert(message: "RESTORE_FAILED".localized, messageType: .error)
                }else{
                    AppLaunch.goToHomeScreen()
                }
            }
        }
    }
    
    @IBAction func subscriptionInfoAction(_ sender: UIButton) {
        let alert = UIAlertController(title: "", message: "SUBSCRIPTION_INFO".localized, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "ok", style: UIAlertAction.Style.default, handler: nil))
        self.present(alert, animated: true, completion: nil)

    }
    
    @IBAction func firstSubscriptionAction(_ sender: UIButton) {
        subscriptionVM.selectedSubscription = .yearly
        setTheme(subscription: .yearly)
    }
    
    @IBAction func secondSubscrionAction(_ sender: UIButton) {
        subscriptionVM.selectedSubscription = .monthly
        setTheme(subscription: .monthly)
    }
    
    @IBAction func subscribeAction(_ sender: UIButton) {
        if UserInfoViewModel.selectedSubscription == .none {
            if subscriptionVM.selectedSubscription == .yearly {
                if let index = self.iapProducts.firstIndex(where: {$0.productIdentifier == "com.typerium.trialWithYearlySubscription"}) {
                    IAPController.shared.purchaseProduct(product: self.iapProducts[index], completion: self.purchaseCompletionBlock)
                }
            } else {
                if let index = self.iapProducts.firstIndex(where: {$0.productIdentifier == "com.typerium.trialWithMonthlysubscription"}) {
                    IAPController.shared.purchaseProduct(product: self.iapProducts[index], completion: self.purchaseCompletionBlock)
                }
            }
        } else {
            if subscriptionVM.selectedSubscription == .yearly {
                if let index = self.iapProducts.firstIndex(where: {$0.productIdentifier == "com.typerium.yearlysubscription"}) {
                    let product = self.iapProducts[index]
                    IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
                }
            } else {
                if let index = self.iapProducts.firstIndex(where: {$0.productIdentifier == "com.typerium.monthlysubscription"}) {
                    let product = self.iapProducts[index]
                    IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
                }
            }
        }
    }
    
    @IBAction func dismissAction(_ sender: UIButton) {
        if isRootView{
            AppLaunch.goToHomeScreen(vc: self)
        }else{
            self.dismiss(animated: true, completion: nil)
        }
    }
}

private extension SubscribeProFeatureVC{
    @objc func dismissVC() {
        //        self.navigationController?.popViewController(animated: true)
    }
    
    func selectedSubscription(subscription: SubscriptionIdentifier) {
        if subscription == .monthly {
            firstSubscription.backgroundColor = UIColor.white.withAlphaComponent(0.5)
            secondSubscription.backgroundColor = UIColor(named: "textClr")?.withAlphaComponent(0.5)
        } else if subscription == .yearly {
            secondSubscription.backgroundColor = UIColor.white.withAlphaComponent(0.5)
            firstSubscription.backgroundColor = UIColor(named: "textClr")?.withAlphaComponent(0.5)
            
        }
        
        if subscription != .none {
            Utils.showLoader()
            self.subscriptionVM.saveInfo { (isSuccess) in
                DispatchQueue.main.async {
                    Utils.hideLoader()
                    _APP_MANAGER.isSubscriptionActive = true
                    AppLaunch.goToHomeScreen()
                }
            }
        }
    }
}

extension SubscribeProFeatureVC {
    private func getAvailableSubscription() {
        self.fetchSubscriptionList()
    }
    
    func fetchReceipt() {
        IAPController.shared.getreceiptString = { [weak self] (receiptString, purchaseIdentifier) in
            guard let self = self else {return}
            DispatchQueue.main.async {
                self.subscriptionVM.selectedSubscription = purchaseIdentifier
                self.subscriptionVM.receipt = receiptString
                self.selectedSubscription(subscription: purchaseIdentifier)
            }
            
        }
    }
    
    func fetchSubscriptionList() {
        let monthly = SubscriptionIdentifier.monthly.rawValue
        let yearly = SubscriptionIdentifier.yearly.rawValue
        let trial = SubscriptionIdentifier.trial.rawValue
        let yearlyTrial = SubscriptionIdentifier.yearlyTrial.rawValue
        
        iapProductIdentifiers = Set([monthly, yearly, trial, yearlyTrial])
        
        IAPController.shared.fetchAvailableProducts(productIdentifiers: iapProductIdentifiers, success: { [weak self] (products) in
            
            self?.iapProducts = products
            self?.iapProducts.sort(by: { $0.price.compare($1.price) == .orderedAscending })
            //            self?.getAppReceipt()
            //            if UserModel.main.is_subscribed{
            //                if let index = self?.subscriptions.index(where: {$0.subscription_id == UserModel.main.subscriptionId}) {
            //                    self?.subscriptions[index].isSubscribed = true
            //                }
            //            }
            
        }, failure: {
            [weak self] (error) in
            
            if let err = error{
                DispatchQueue.main.async {
                    let alertController = UIAlertController(title: "Error in fetching products!".localized, message: err.localizedDescription, preferredStyle: .alert)
                    let alertAction = UIAlertAction(title: "Ok".localized, style: .cancel, handler: nil)
                    alertController.addAction(alertAction)
                    self?.present(alertController, animated: true, completion: nil)
                }
            }
        })
        
    }
    
    @objc func restorePurchases() {
        IAPController.shared.restoreIAPProducts(success: purchaseCompletionBlock, failure: {
            [weak self] (error) in
            
            if let err = error{
                let alertController = UIAlertController(title: "RESTORE_ERROR".localized, message: err.localizedDescription, preferredStyle: .alert)
                let alertAction = UIAlertAction(title: "OK".localized, style: .cancel, handler: nil)
                alertController.addAction(alertAction)
                self?.present(alertController, animated: true, completion: nil)
            }
        })
    }
    
}
