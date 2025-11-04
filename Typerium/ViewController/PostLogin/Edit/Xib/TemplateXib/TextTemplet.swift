//
//  TextTemplet.swift
//  TextOverlayWithImage
//
//  Created by Admin on 12/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class TextTemplet: UIView {
    @IBOutlet weak var innerView: UIView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var dottedView: UIView!
    @IBOutlet weak var dragBtn: UIButton!
    @IBOutlet weak var copyBtn: UIButton!
    @IBOutlet weak var crossBtn: UIButton!
    @IBOutlet weak var upperLeftImageView: UIImageView!
    @IBOutlet weak var lowerRightImageView: UIImageView!
    @IBOutlet weak var upperHorizontalImageView: UIImageView!
    @IBOutlet weak var lowerHorizontalImageView: UIImageView!
    @IBOutlet weak var tempateUpperPadding: NSLayoutConstraint!
    @IBOutlet weak var tempateLowerPadding: NSLayoutConstraint!
    var isSelectedTemplate : Bool = false
    
    func prepareForSelection(_ isSelected: Bool) {
        guard dottedView != nil else {
            return
        }
        
        self.dragBtn.isHidden = !isSelected
        self.copyBtn.isHidden = !isSelected
        self.crossBtn.isHidden = !isSelected
        
        if isSelected {
            self.dottedView.drawDottedBoarder()
        } else {
            self.dottedView.deleteDrawing()
        }
    }
    
    func setQuotesState(_ templateType: TemplateEnum) {
        if templateType == .simpleTextTemplate || templateType == .Pictograms || templateType == .multiLineTemplate || templateType == .stylish || templateType == .writeTemplate || templateType == .time_To_Shine || templateType == .storms_Coming || templateType == .fresh_Fruit_Juice || templateType == .style || templateType == .wanted || templateType == .friends_Forever || templateType == .stranger || templateType == .harder{
            self.lowerRightImageView.isHidden = true
            self.upperLeftImageView.isHidden = true
            self.lowerHorizontalImageView.isHidden = true
            self.upperHorizontalImageView.isHidden = true
            tempateLowerPadding.constant = 10
            tempateUpperPadding.constant = 10
        }else if templateType == .quotesTemplate{
            self.lowerRightImageView.isHidden = false
            self.upperLeftImageView.isHidden = false
            self.lowerHorizontalImageView.isHidden = true
            self.upperHorizontalImageView.isHidden = true
            tempateLowerPadding.constant = 16
            tempateUpperPadding.constant = 16
        }else if templateType == .topBottomImage{
            self.lowerRightImageView.isHidden = true
            self.upperLeftImageView.isHidden = true
            self.lowerHorizontalImageView.isHidden = false
            self.upperHorizontalImageView.isHidden = false
            tempateLowerPadding.constant = 18
            tempateUpperPadding.constant = 18
        }
    }
    
    func setBoarder(forTemp: Bool, boarderColor: UIColor) {
        if forTemp {
            innerView.layer.borderWidth = 4
            innerView.layer.borderColor = boarderColor.cgColor
        }else{
            innerView.layer.borderWidth = 0
        }
    }
}

extension UIView{
    func drawDottedBoarder() {
        let yourViewBorder = CAShapeLayer()
        yourViewBorder.strokeColor = UIColor.white.withAlphaComponent(0.5).cgColor
        yourViewBorder.lineDashPattern = [5, 5]
        yourViewBorder.frame = self.bounds
        yourViewBorder.fillColor = nil
        yourViewBorder.path = UIBezierPath(rect: self.bounds).cgPath
        yourViewBorder.name = "dotted"
        self.layer.addSublayer(yourViewBorder)
    }
    
    func deleteDrawing() {
        if let subLayers = self.layer.sublayers{
            for layer in subLayers {
                if(layer.name == "dotted"){
                    layer.removeFromSuperlayer()
                }
            }
        }
    }
}
