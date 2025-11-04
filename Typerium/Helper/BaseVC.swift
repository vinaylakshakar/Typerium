//
//  BaseVC.swift
//  Typerium
//
//  Created by Admin on 22/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class BaseVC: UIViewController {
    // MARK:- Variables-
    override var preferredStatusBarStyle: UIStatusBarStyle{
        return .lightContent
    }
    
    var setNavigationBarColor = UIColor(){
        didSet{
            self.navigationController?.navigationBar.barTintColor = setNavigationBarColor
            self.navigationController?.navigationBar.isTranslucent = false
        }
    }
    
    // MARK:- Life Cycle-
    override func viewDidLoad() {
        super.viewDidLoad()
        self.additionAttributes()
    }
    
    
}

extension BaseVC {
    //MARK: - Set Back Button -
    func setBackButton(image: UIImage = UIImage(named: "BackArrow")!){
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(self.backButtonTapped))
        self.navigationController?.navigationBar.backIndicatorImage = image
        self.navigationController?.navigationBar.backIndicatorTransitionMaskImage = image
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.shadowColor = .clear
        } else {
            self.navigationController?.navigationBar.shadowImage = UIImage()
            self.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
            self.navigationController?.navigationBar.shadowColor = .clear
            
        }
    }
    
    func clearNavigationLine() {
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.shadowColor = .clear
        } else {
            self.navigationController?.navigationBar.shadowImage = UIImage()
            self.navigationController?.navigationBar.setBackgroundImage(UIImage(), for: .default)
            self.navigationController?.navigationBar.shadowColor = .clear
            
        }
    }
    
    //MARK: - Back button action -
    @objc func backButtonTapped(){
        _ = self.navigationController?.popViewController(animated: true)
    }
    
    //MARK: - Customised nav -
    private func additionAttributes(){
        
        self.navigationController?.navigationBar.isTranslucent = false
        navigationController?.navigationBar.barStyle = .black
        self.navigationController?.navigationBar.tintColor = UIColor(named: "BlueBackClr")
        self.navigationController?.navigationBar.barTintColor = UIColor(named: "blackClr")
        self.navigationController?.navigationBar.backgroundColor = UIColor(named: "blackClr")
        self.navigationController?.view.backgroundColor = UIColor(named: "blackClr")
        
        self.navigationBarApperance()
        
    }
    
    
    //MARK: - Customised Navigation For large title-
    func navigationBarApperance() {
        if #available(iOS 13.0, *) {
            let navBarAppearance = UINavigationBarAppearance()
            navBarAppearance.configureWithOpaqueBackground()
            navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            navBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            navBarAppearance.backgroundColor = UIColor(named: "blackClr")
            navBarAppearance.backgroundImage = UIImage()
            navBarAppearance.shadowImage = UIImage()
            navBarAppearance.shadowColor = .clear
            
            let navBarAppearance2 = UINavigationBarAppearance()
            navBarAppearance2.configureWithOpaqueBackground()
            navBarAppearance2.titleTextAttributes = [.foregroundColor: UIColor.white]
            navBarAppearance2.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            navBarAppearance2.backgroundColor = UIColor(named: "blackClr")
            
            self.navigationController?.navigationBar.standardAppearance = navBarAppearance2
            self.navigationController?.navigationBar.scrollEdgeAppearance = navBarAppearance
        }
    }
    
    //MARK: -Customised navigation for large title -
    func customiseNavigationToLargeTitle() {
        self.navigationController?.navigationBar.prefersLargeTitles = true
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.navigationItem.setHidesBackButton(true, animated: true);
        
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.shadowImage = UIImage(named: "divider")//getGradientColor()
        } else {
            self.navigationController?.navigationBar.shadowImage = UIColor(red: 215/255, green: 215/255, blue: 215/255, alpha: 1.0).image(CGSize(width: self.view.frame.width, height: 1))
        }
    }
    
    func setShadowGradient() {
        if #available(iOS 13.0, *) {
            self.navigationController?.navigationBar.standardAppearance.shadowImage = UIImage(named: "divider")//getGradientColor()
        } else {
            self.navigationController?.navigationBar.shadowImage = UIColor(red: 215/255, green: 215/255, blue: 215/255, alpha: 1.0).image(CGSize(width: self.view.frame.width, height: 1))
        }
    }
    
    //MARK: - Set gradient color -
    func getGradientColor() -> UIImage{
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: 1)
        gradientLayer.colors = [UIColor(named: "blackClr")!.cgColor, UIColor.white.cgColor, UIColor(named: "blackClr")!.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        
        // Render the gradient to UIImage
        UIGraphicsBeginImageContext(gradientLayer.bounds.size)
        gradientLayer.render(in: UIGraphicsGetCurrentContext()!)
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        
        return image
    }
    //MARK: - set large navigation title with multicolor -
    func setLargeNavTitle(mainString : String, subString : String) {
        guard  self.navigationController!.navigationBar.bounds.height > 44 + 10  else {return}
        let titleLabel = UILabel()
        let attributedString1 = NSMutableAttributedString(string: mainString)
        
        let fullRange = NSRange(location: 0, length: attributedString1.length)
        attributedString1.addAttribute(NSAttributedString.Key.font, value: UIFont.boldFontOfSize(28)!, range: fullRange)
        attributedString1.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.white, range: fullRange)
        
        let range: NSRange = attributedString1.mutableString.range(of: subString, options: .caseInsensitive)
        attributedString1.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor(named: "BlueBackClr")!, range: range)
        titleLabel.attributedText = attributedString1
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.tag = 321
        navigationController?.navigationBar.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leftAnchor.constraint(equalTo: self.navigationController!.navigationBar.leftAnchor,
                                             constant: 30),
            titleLabel.bottomAnchor.constraint(equalTo: self.navigationController!.navigationBar.bottomAnchor,
                                               constant: 6),
            titleLabel.heightAnchor.constraint(equalToConstant: 50),
            titleLabel.widthAnchor.constraint(equalToConstant: 200)
        ])
    }
    //MARK: - Remove label from navigationbar -
    func removeFromNavigationBar() {
        guard let navigationController = navigationController else { return  }
        for view in navigationController.navigationBar.subviews {
            if let label = view as? UILabel, label.tag == 321 {
                label.removeFromSuperview()
            }
        }
    }
    
    func setNavBarRightButtonItems(rightButtons: [UIBarButtonItem]){
        self.navigationItem.rightBarButtonItems = rightButtons
    }
    
    func setNavigationTitleView(titleView: UIView){
        self.navigationController?.navigationItem.titleView = titleView
    }
    
    func setNavBarRightButton(image: UIImage?){
        let button = UIBarButtonItem(image: image, style: .plain, target: self, action: #selector(self.rightbarButtonTapped))
        self.setNavBarRightButtonItems(rightButtons: [button])
    }
    
    func setNavBarRightButton(title: String?){
        let button = UIBarButtonItem(title: title, style: .done, target: self, action: #selector(self.rightbarButtonTapped))
        self.setNavBarRightButtonItems(rightButtons: [button])
    }
    
    @objc func rightbarButtonTapped(){
        assertionFailure("Must be overridden in the class that implements rightBarButton")
    }
    
}

extension BaseVC{
    final func setStatusBar(image : UIImage) {
        if #available(iOS 13.0, *) {
            let app = UIApplication.shared
            let statusBarHeight: CGFloat = app.statusBarFrame.size.height
            
            let statusbarView = UIImageView(image: image)
            statusbarView.contentMode = .scaleToFill
            statusbarView.tag = 9876
            statusbarView.backgroundColor = UIColor(named: "blackClr")!
            view.addSubview(statusbarView)
            
            statusbarView.translatesAutoresizingMaskIntoConstraints = false
            statusbarView.heightAnchor
                .constraint(equalToConstant: statusBarHeight).isActive = true
            statusbarView.widthAnchor
                .constraint(equalTo: view.widthAnchor, multiplier: 1.0).isActive = true
            statusbarView.topAnchor
                .constraint(equalTo: view.topAnchor).isActive = true
            statusbarView.centerXAnchor
                .constraint(equalTo: view.centerXAnchor).isActive = true
        } else {
            let statusBar = UIApplication.shared.value(forKeyPath: "statusBarWindow.statusBar") as? UIView
            let statusbarView = UIImageView(image: image)
            statusbarView.contentMode = .scaleToFill
            statusbarView.tag = 9876
            statusbarView.backgroundColor = UIColor(named: "blackClr")!
            statusBar?.addSubview(statusbarView)
            statusBar?.backgroundColor = UIColor(named: "blackClr")!
        }
    }
    
    func removeStatusBar(){
        let view = self.view.viewWithTag(9876)
        view?.removeFromSuperview()
    }
}
