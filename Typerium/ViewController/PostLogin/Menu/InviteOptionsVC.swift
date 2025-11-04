//
//  InviteOptionsVC.swift
//  Typerium
//
//  Created by Admin on 20/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import MessageUI
import FBSDKShareKit

let EmailTo = "support@typerium.com"
let EmailSubject = "Support/Feedback"
let appstoreLink = "https://itunes.apple.com/us/app/apple-store/id1536765114?mt=8"

enum InviteViewType {
    case Email
    case Other
}

class InviteOptionsVC: UIViewController {
    //MARK: - IBOutlet -
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var viewHeight: NSLayoutConstraint!
    var inviteType : InviteViewType = .Other
    
    var placeHolder = [["image": "share facebook","title": "FACEBOOK_MESSENGER".localized], ["image" : "share facebook","title":"FACEBOOK_POST".localized], ["image" : "tweet","title":"TWITTER".localized]]
//    ["image" : "pinterest","title":"PINTEREST".localized], ["image" : "instagram","title":"INSTAGRAM".localized]
    
    var emailPlaceHolder = [["image" : "gmail", "title":"GMAIL".localized],["image" : "InviteViaEmail", "title":"MAIL".localized]]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        registerCell()
        initialSetup()
        viewHeight.constant =  inviteType == .Other ?  CGFloat(((60 * placeHolder.count) + 104)) : CGFloat(((60 * emailPlaceHolder.count) + 104))
    }
    
    
    //MARK: - IBAction -
    @IBAction func closeAction(_ sender: UIButton) {
        self.dismiss(animated: false, completion: nil)
    }
    
}
//MARK: - Tableview Delegate and Datasource -
extension InviteOptionsVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return inviteType == .Other ?  placeHolder.count : emailPlaceHolder.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
        cell.titleLbl.font =  UIFont.regularFontOfSize(17)
        if inviteType == .Other {
            cell.titleLbl.text = placeHolder[indexPath.row]["title"]
            if let imageName = placeHolder[indexPath.row]["image"]{
                cell.icon.image = UIImage(named: imageName)
            }
        } else {
            cell.titleLbl.text = emailPlaceHolder[indexPath.row]["title"]
            if let imageName = emailPlaceHolder[indexPath.row]["image"]{
                cell.icon.image = UIImage(named: imageName)
            }
        }
        
        cell.selectionStyle = .none
        cell.contentView.backgroundColor = UIColor(named: "textFieldBackClr")
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.005
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if inviteType == .Other {
            if indexPath.row == 0{
                let content = ShareLinkContent()
                content.contentURL = URL.init(string: appstoreLink)! //your link
                content.quote = "SHARING_MESSAGE".localized
                let dialog = MessageDialog()
                dialog.shareContent = content
                dialog.shouldFailOnDataError = false
                
                if dialog.canShow {
                    dialog.show()
                }
            }else if indexPath.row == 1{
                shareTextOnFaceBook()
            }else if indexPath.row == 2{
                shareTextOnTwitter()
            }
        }else{
            if indexPath.row == 0{
                openGmailEmail()
            }else{
                shareWithMail()
            }
        }
    }
    
}
//MARK: - Private Functions -
private extension InviteOptionsVC{
    func registerCell() {
        tableView.register(UINib(nibName: "MenuCell", bundle: Bundle.main), forCellReuseIdentifier: "MenuCell")
    }
    
    func initialSetup() {
        mainView.layer.cornerRadius = 30
        mainView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
    
    func shareWithMail() {
        let emailStr = "\(EmailTo)?subject=\(EmailSubject)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        if let url = URL(string: "mailto:\(emailStr ?? "")") {
            UIApplication.shared.open(url)
        }
    }
    
}

extension InviteOptionsVC : MFMailComposeViewControllerDelegate{
    func openGmailEmail()  {
        // If user has not setup any email account in the iOS Mail app
        if !MFMailComposeViewController.canSendMail() {
            let urlval = URL(string: "mailto:" + EmailTo)
            if let url = urlval{
                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
                } else {
                    UIApplication.shared.openURL(url)
                }
            }
            return
        }
        
        // Use the iOS Mail app
        let composeVC = MFMailComposeViewController()
        composeVC.mailComposeDelegate = self
        composeVC.setToRecipients([EmailTo])
        composeVC.setSubject("Help")
        composeVC.setMessageBody("", isHTML: false)

        // Present the view controller modally.
        self.present(composeVC, animated: true, completion: nil)
    }
    
    // MARK: MailComposeViewControllerDelegate
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        // Dismiss the mail compose view controller.
        controller.dismiss(animated: true, completion: nil)
    }
    
    func shareTextOnFaceBook() {
        let shareContent = ShareLinkContent()
        shareContent.contentURL = URL.init(string: appstoreLink)! //your link
        shareContent.quote = "SHARING_MESSAGE".localized
        
        let sharedDialoge = ShareDialog()
        sharedDialoge.shareContent = shareContent

        sharedDialoge.fromViewController = self
        sharedDialoge.mode = .automatic

        
        if sharedDialoge.canShow {
            delay(1.0) {
                sharedDialoge.show()
            }
        } else {
            print("Install Facebook client app to share image")
        }
    }
    
    func shareTextOnTwitter() {
        let tweetText = "SHARING_MESSAGE".localized
        
        let shareString = "https://twitter.com/intent/tweet?text=\(tweetText)&url=\(appstoreLink)"
        
        // encode a space to %20 for example
        let escapedShareString = shareString.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed)!
        
        // cast to an url
        
        
        if let url = URL(string: escapedShareString), UIApplication.shared.canOpenURL(url){
            // open in safari
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}
