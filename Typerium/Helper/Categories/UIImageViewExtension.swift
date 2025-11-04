//
//  UIImageViewExtension.swift
//  Typerium
//
//  Created by Admin on 25/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

extension UIImageView {
    func rotate360Degrees(duration: CFTimeInterval = 0.8, completionDelegate: AnyObject? = nil) {
        let rotateAnimation = CABasicAnimation(keyPath: "transform.rotation")
        rotateAnimation.fromValue = 0.0
        rotateAnimation.toValue = CGFloat(Double.pi * 2)
        rotateAnimation.duration = duration
        
        if let delegate: CAAnimationDelegate = completionDelegate as! CAAnimationDelegate? {
            rotateAnimation.delegate = delegate
        }
        rotateAnimation.repeatCount = HUGE
        
        self.layer.add(rotateAnimation, forKey: nil)
    }
    
    func UIImageViewShadow(opacity : CGFloat, shadowColor : UIColor, shadowBlurRadius : CGFloat){
        self.layer.masksToBounds = false
        self.layer.shadowOffset = CGSize(width: 1, height: 1)
        self.layer.rasterizationScale = UIScreen.main.scale
        self.layer.shadowRadius = (shadowBlurRadius * 10)
        self.layer.shadowOpacity = Float(opacity)
        self.layer.shadowColor = shadowColor.cgColor
    }
    

}

extension UIImage{
    func imageWithColor(color: UIColor?) -> UIImage {
        guard let color = color else {
            return self
        }
           UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
           color.setFill()

           let context = UIGraphicsGetCurrentContext()
           context?.translateBy(x: 0, y: self.size.height)
           context?.scaleBy(x: 1.0, y: -1.0)
           context?.setBlendMode(CGBlendMode.normal)

           let rect = CGRect(origin: .zero, size: CGSize(width: self.size.width, height: self.size.height))
           context?.clip(to: rect, mask: self.cgImage!)
           context?.fill(rect)

           let newImage = UIGraphicsGetImageFromCurrentImageContext()
           UIGraphicsEndImageContext()

           return newImage!
       }
    
    static func gradientImageWithBounds(bounds: CGRect, colors: [CGColor], point : Double = 0) -> UIImage {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame =  bounds
        gradientLayer.colors = colors
        
        let x: Double! = point
        let a = pow(sinf(Float(2.0 * .pi * ((x + 0.75) / 2.0))),2.0);
        let b = pow(sinf(Float(2 * .pi * ((x+0.0)/2))),2);
        let c = pow(sinf(Float(2 * .pi * ((x+0.25)/2))),2);
        let d = pow(sinf(Float(2 * .pi * ((x+0.5)/2))),2);
        
        gradientLayer.startPoint = CGPoint(x: CGFloat(c),y: CGFloat(d))
        gradientLayer.endPoint = CGPoint(x: CGFloat(a),y:CGFloat(b))
        
        UIGraphicsBeginImageContext(gradientLayer.bounds.size)
        gradientLayer.render(in: UIGraphicsGetCurrentContext()!)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image!
    }
    
    
    func maskWithGradientColor(color : [UIColor], degree : CGFloat = 0) -> UIImage? {
        
        let maskImage = self.cgImage
        let width = self.size.width
        let height = self.size.height
        let bounds = CGRect(x: 0, y: 0, width: width, height: height)
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let bitmapContext = CGContext(data: nil,
                                      width: Int(width),
                                      height: Int(height),
                                      bitsPerComponent: 8,
                                      bytesPerRow: 0,
                                      space: colorSpace,
                                      bitmapInfo: bitmapInfo.rawValue)
        
        let locations:[CGFloat] = [0.0, 1.0]
        //        let bottom = UIColor(red: 1, green: 0, blue: 0, alpha: 1).cgColor
        //        let top = UIColor(red: 0, green: 1, blue: 0, alpha: 0).cgColor
        let bottom = color.last?.cgColor
        let top = color.first?.cgColor
        let colors = [top, bottom] as CFArray //[top, bottom] as CFArray
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations)
        
        let center = CGPoint(x: width/2, y: height/2)
        
        let startPoint = CGPoint(x: center.x - cos (degree) * width/2, y: center.y - sin(degree) * height/2)
        let endPoint = CGPoint(x: center.x + cos (degree) * width/2, y: center.y + sin(degree) * height/2)
        
        bitmapContext!.clip(to: bounds, mask: maskImage!)
        bitmapContext!.drawLinearGradient(gradient!, start: startPoint, end: endPoint, options: CGGradientDrawingOptions(rawValue: UInt32(0)))
        
        if let cImage = bitmapContext!.makeImage() {
            let coloredImage = UIImage(cgImage: cImage)
            return coloredImage
        }
        else  {
            return nil
        }
    }
    
    
}

extension UIColor {
    static var random: UIColor {
        return .init(hue: .random(in: 0...1), saturation: 1, brightness: 1, alpha: 1)
    }
    
    convenience init(hexString: String) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: CGFloat(a) / 255)
    }
}

