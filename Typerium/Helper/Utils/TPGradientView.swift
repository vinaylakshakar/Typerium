//
//  TPGradientView.swift
//  Typerium
//
//  Created by Mohit Kumar on 20/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class TPGradientView: UIView {

    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    convenience init() {
        self.init(frame: CGRect.zero)
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupView()
    }

    func setupView() {
        setViewProp()
    }
    
    func setViewProp() {
        translatesAutoresizingMaskIntoConstraints = false
        self.layer.cornerRadius = 8.0
        self.clipsToBounds = true
//        setGradientBackground(colorTop: .white, colorBottom: UIColor(named: "blackClr")!, gradientView: self)
    }

    func setGradientBackground(colorTop: UIColor, colorBottom: UIColor, gradientView : UIView){
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [UIColor.white.cgColor, colorBottom.cgColor, colorBottom.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0.0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1.0, y: 0.5)
        gradientLayer.locations = [NSNumber(floatLiteral: 0.2), NSNumber(floatLiteral: 0.7), NSNumber(floatLiteral: 1.0)]
        gradientLayer.frame = gradientView.bounds

        gradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
}
