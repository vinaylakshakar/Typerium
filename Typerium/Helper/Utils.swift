//
//  Utils.swift
//  Typerium
//
//  Created by Admin on 20/02/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class Utils: NSObject {
    class func setInitialLabelProp(_ lbl: UILabel, textColor: UIColor, font: UIFont, text: String? = nil) {
        lbl.textColor = textColor
        lbl.font = font
        
        guard let textStr = text else {
            return
        }
        
        lbl.text = textStr
    }
    
    class func setInitialButtonProp(_ btn: UIButton, titleColor: UIColor, font: UIFont, text: String? = nil) {
        btn.setTitleColor(titleColor, for: .normal)
        btn.titleLabel?.font = font
        
        guard let textStr = text else {
            return
        }
        
        btn.setTitle(textStr, for: .normal)
    }
    
    class func getStringSizeForFont(font: UIFont, myText: String) -> CGSize {
        let fontAttributes = [NSAttributedString.Key.font: font]
        let size = (myText as NSString).size(withAttributes: fontAttributes)
        
        return size
    }
    
    //MARK: - Set gradient color -
    class func getGradientColor() -> UIImage{
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: 1)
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
    
    /// Show Activity Loader
    class func showLoader() {
        DispatchQueue.mainQueueAsync {
            if let vc = _APP_DELEGATE.window?.rootViewController {
                vc.startNYLoader()
            }
        }
    }
    
    /// Hide Activity Loader
    class func hideLoader() {
        DispatchQueue.mainQueueAsync {
            if let vc = _APP_DELEGATE.window?.rootViewController {
                vc.stopAnimating()
            }
        }
    }
    
    class func deleteTempFile( urlString : String){
        let filePath = URL(string: urlString)!
        guard FileManager.default.fileExists(atPath: filePath.path) else {
            return
        }
        
        do {
            try FileManager.default.removeItem(atPath: filePath.path)
        }catch{
            fatalError("Unable to delete file: \(error) : \(#function).")
        }
    }
    
    class func saveImageInDocumentDirectory(image : UIImage, _ block : @escaping blockCompletedWith) {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileName = "bg_\(Date().toMillis() ?? 1).png"
        let fileURL = documentsDirectory.appendingPathComponent(fileName)
        if let data = image.pngData(),
          !FileManager.default.fileExists(atPath: fileURL.path) {
            do {
                // writes the image data to disk
                try data.write(to: fileURL)
                print("file saved\(fileURL.absoluteString)")
                block(true , fileURL.absoluteString)
            } catch {
                print("error saving file:", error)
                block(false, error.localizedDescription)
            }
        }
    }
    
    class func getImage(urlString: String, block: @escaping (UIImage?) -> Void){
        let urlVal = URL(string: urlString)
        
        if let url = urlVal{
            DispatchQueue.global().async {
                let data = try? Data(contentsOf: url) //make sure your image in this url does exist, otherwise unwrap in a if let check / try-catch
                DispatchQueue.main.async {
                    Utils.hideLoader()
                    guard data != nil else {
                        block(nil)
                        return
                    }
                    
                    let img = UIImage(data: data!)
                    block(img)
                }
            }
        }
    }
    
   class func isValidPassword(password: String) -> Bool {
        let passwordRegEx = "^(?=.*[a-z])(?=.*[$@$#!%*?&])[A-Za-z\\d$@$#!%*?&]{6,16}"
        let passwordTest = NSPredicate(format:"SELF MATCHES %@", passwordRegEx)
        let result = passwordTest.evaluate(with: password)
        return result
    }
}

extension DispatchQueue{
    class func mainQueueAsync(_ closure:@escaping ()->()){
           self.main.async(execute: {
               closure()
           })
       }
}
