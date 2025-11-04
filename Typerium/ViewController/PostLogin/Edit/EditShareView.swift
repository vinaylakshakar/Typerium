//
//  EditShareView.swift
//  Typerium
//
//  Created by Admin on 12/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import FBSDKShareKit

protocol EditShareViewDelegate {
    func closeEditShareView()
}

class EditShareView: UIViewController {
    //MARK: - IBOutlet -
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    var shareList = [["image": "profile", "title":"SAVE_TO_MY_PROFILE".localized], ["image" : "download", "title": "DOWNLOAD".localized], ["image" : "share facebook", "title": "PUBLISH_AS_FACEBOOK_POST".localized], ["image": "instagram", "title": "PUBLISH_ON_INSTAGRAM".localized]]
    //["image" :"share facebook", "title":"SHARE_IN_MESSENGER".localized], ["image" : "tweet","title":"TWEET".localized], ["image": "pinterest", "title": "PUBLISH_ON_PINTEREST".localized]
    var editFrameView : UIImageView!
    var isColorImage : Bool!
    var layOutInfo: LayoutInfoViewModel!
    var editVM: EditVM!
    var delegate : EditShareViewDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        initialSetup()
    }
    //MARK: - IBAction -
    @IBAction func closeAction(_ sender: UIButton) {
        delegate?.closeEditShareView()
        self.dismiss(animated: false, completion: nil)
    }
    
}

//MARK: - Tableview Delegate and Datasource -
extension EditShareView : UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return shareList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ShareCell", for: indexPath) as! ShareCell
        cell.title.font = UIFont.regularFontOfSize(15)
        cell.title.text = shareList[indexPath.row]["title"]
        if let imageName = shareList[indexPath.row]["image"]{
            cell.iconImage.image = UIImage(named: imageName)
        }
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 46
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.005
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.dismiss(animated: false, completion: nil)
        if indexPath.row == 0 {
            guard let img = getCraftedImage() else {
                return
            }
            
            Utils.showLoader()
            UserCreationsViewModel.saveImage(image: img, editVM: self.editVM, layoutInfo: layOutInfo) { (isSuccess) in
                DispatchQueue.main.async {
                    Utils.hideLoader()
                    guard isSuccess else {
                        _APP_ALERT.popAlert(message: "ID_NETWORK_ISSUE_MESSAGE".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
                        return
                    }
                    
                    _APP_ALERT.popAlert(message: "ID_IMAGE_SAVED".localized, messageType: .success, alertScreenType: .WithLargeTitleTextNavigation)
                }
            }
        } else if indexPath.row == 1 {
            saveImage()
        } else if indexPath.row == 2 {
            guard let img = getCraftedImage() else {
                return
            }
            
            let shareImage = SharePhoto()
            shareImage.image = img //Image from your imageview
            shareImage.isUserGenerated = true

            let content = SharePhotoContent()
            content.photos = [shareImage]
            let sharedDialoge = ShareDialog()
            sharedDialoge.shareContent = content

            sharedDialoge.fromViewController = self
            sharedDialoge.mode = .automatic

            
            if sharedDialoge.canShow {
                delay(1.0) {
                    sharedDialoge.show()
                }
            } else {
                print("Install Facebook client app to share image")
            }
        } else if indexPath.row == 3 {
            guard let img = getCraftedImage() else {
                return
            }
            
            postImageToInstagram(image: img)
        }
    }
    
    func postImageToInstagram(image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        guard error == nil else {
            print(error ?? "Error in Image saving for Insta Posting")
            return
        }
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        
        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        
        if let lastAsset = fetchResult.firstObject {
            let url = URL(string: "instagram://library?LocalIdentifier=\(lastAsset.localIdentifier)")!
            
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                _APP_ALERT.popAlert(message: "ID_NO_INSTAGRAM".localized, messageType: .error, alertScreenType: .WithLargeTitleTextNavigation)
            }
        }
    }
}
//MARK: - Private Functions -
private extension EditShareView{
    func registerCell() {
        tableView.register(UINib(nibName: "ShareCell", bundle: Bundle.main), forCellReuseIdentifier: "ShareCell")
    }
    
    func initialSetup() {
        mainView.layer.cornerRadius = 30
        mainView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
    
    func getCraftedImage() -> UIImage?{
        if isColorImage{
            if let img = buildImage(inImage: editFrameView.backgroundColor?.image(editFrameView.frame.size) ?? UIImage(), editFrameView: editFrameView){
                return img
            }
            return nil
        }
        if let craftedImage = editFrameView.image{
            if let img =  buildImage(inImage: craftedImage, editFrameView: editFrameView){
                return img
            }
        }
        return nil
    }
    
    func saveImage() {
        if isColorImage{
            if let img = buildImage(inImage: editFrameView.backgroundColor?.image(editFrameView.frame.size) ?? UIImage(), editFrameView: editFrameView){
                saveImageInGallary(img)
            }
            return
        }
        if let craftedImage = editFrameView.image{
            if let img =  buildImage(inImage: craftedImage, editFrameView: editFrameView){
                saveImageInGallary(img)
            }
        }
    }
    
    func buildImage(inImage image: UIImage, editFrameView : UIImageView) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(editFrameView.frame.size, false, UIScreen.main.scale)
        if let context : CGContext = UIGraphicsGetCurrentContext(){
            editFrameView.layer.render(in: context)
            let newImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()
            return newImage
        }
        return nil
    }
    
    func saveImageInGallary(_ image : UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        
        _APP_ALERT.popAlert(message: "ID_IMG_SAVED_GAL".localized, messageType: .success, alertScreenType: .WithLargeTitleTextNavigation)
    }
}

extension EditShareView : UIDocumentInteractionControllerDelegate{
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return _APP_DELEGATE.window?.rootViewController ?? self
    }
}
