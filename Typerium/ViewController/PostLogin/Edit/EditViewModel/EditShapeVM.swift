//
//  EditShapeVM.swift
//  Typerium
//
//  Created by Admin on 20/07/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

struct EditShapeVM {
    var imageId : Int? = nil
    
    var shapesView = ShapeTemplateView()
    
    var shapesColorOpacity: (color: UIColor?, opacityVal: CGFloat) = (color: nil, opacityVal : 1.0)
    
    var shapesShadowColorOpacity: (color:UIColor, opacityVal : CGFloat) = (color: .black, opacityVal : 0.0)
    var shapesShadowBlur: (color:UIColor, radiusVal : CGFloat) = (color:.black, radiusVal : 0.0)
    var shapesGradientColor: (startColor: UIColor, endColor: UIColor, gradientColor: UIColor, direction: CGFloat) = (startColor: .black, endColor: .black, gradientColor: .black, direction: 1.0)
    var isShapeGradientColor = false
    var shadowGradientColorDirectionSlider : Float = 1
    
    var shapeFrame: CGRect!
    var shapeScaleVal: CGFloat = 1.0
    var shapeRotationAngle: CGFloat = 0.0
}

extension EditShapeVM : Equatable{
    static func == (lhs: EditShapeVM, rhs: EditShapeVM) -> Bool {
        return lhs.shapesView == rhs.shapesView &&
        lhs.shapesColorOpacity == rhs.shapesColorOpacity &&
        lhs.shapesShadowColorOpacity == rhs.shapesShadowColorOpacity &&
        lhs.shapesShadowBlur == rhs.shapesShadowBlur &&
        lhs.shapesShadowBlur.color == rhs.shapesShadowBlur.color &&
        lhs.shapesGradientColor == rhs.shapesGradientColor &&
        lhs.shadowGradientColorDirectionSlider == rhs.shadowGradientColorDirectionSlider 
    }

}
