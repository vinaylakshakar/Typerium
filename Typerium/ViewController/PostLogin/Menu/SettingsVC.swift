//
//  SettingsVC.swift
//  Typerium
//
//  Created by Admin on 19/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class SettingsVC: UIViewController {
@IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var pushedView: UIView!
    var placeHolder = [["imageName": "InviteFriends", "displayName": "INVITE_FRIENDS".localized], ["imageName": "TermsPrivacy", "displayName": "TERMS_&_PRIVACY".localized], ["imageName": "Help", "displayName": "HELP".localized], ["imageName": "DeactivateAccount", "displayName": "DEACTIVATE_ACCOUNT".localized]]
    
    //["imageName": "About", "displayName": "ABOUT".localized],["imageName": "Security", "displayName": "SECURITY".localized]
    
    override func viewDidLoad() {
        super.viewDidLoad()

        registerCell()
        pushedView.isHidden = true
        pushedView.alpha = 0
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }

}

extension SettingsVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return placeHolder.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
        let rowInfo = placeHolder[indexPath.row]
        cell.titleLbl.text = rowInfo["displayName"]
        cell.icon.image = UIImage(named: rowInfo["imageName"]!)
        if indexPath.row == placeHolder.count - 1{
            cell.titleLbl.textColor = UIColor(named: "MenuOptColor")
        }else{
            cell.titleLbl.textColor = UIColor.white
        }
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch indexPath.row {
        case 0:
            let invite = self.storyboard?.instantiateViewController(withIdentifier: "InviteVC") as! InviteVC
            pushedView.addSubview(invite.view)
            addChild(invite)
            pushedView.isHidden = false
            UIView.animate(withDuration: 0.5) {
                self.pushedView.alpha = 1
            }
        case 1:
            let webView = self.storyboard?.instantiateViewController(withIdentifier: "WebViewVC") as! WebViewVC
            webView.type = .Terms_Privacy
            self.navigationController?.pushViewController(webView, animated: true)
//        case 2:
//            let webView = self.storyboard?.instantiateViewController(withIdentifier: "WebViewVC") as! WebViewVC
//            webView.type = .Security
//            self.navigationController?.pushViewController(webView, animated: true)
        case 2:
            let contact = self.storyboard?.instantiateViewController(withIdentifier: "ContactUsVC") as! ContactUsVC
            self.navigationController?.pushViewController(contact, animated: true)
//        case 4:
//            let webView = self.storyboard?.instantiateViewController(withIdentifier: "WebViewVC") as! WebViewVC
//            webView.type = .About
//            self.navigationController?.pushViewController(webView, animated: true)
        case 3:
            UserInfoViewModel.deactivateAcc(status: true) { (isSuccess) in
                guard isSuccess else {
                    return
                }
                
                _APP_MANAGER.logoutUser()
            }
        default:
            break
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = Bundle.main.loadNibNamed("TitleHeader", owner: nil, options: nil)?.first as! TitleHeader
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == placeHolder.count - 1{
            return 100
        }
        return 50
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 150
    }
    
}

private extension SettingsVC {
    func registerCell() {
        tableView.register(UINib(nibName: "MenuCell", bundle: Bundle.main), forCellReuseIdentifier: "MenuCell")
    }
    
    @IBAction func dismissAction(sender : UIButton){
        
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseInOut, animations: {
            (self.parent as! MenuVC).pushedView.alpha = 0
        }) { (complete) in
            (self.parent as! MenuVC).pushedView.isHidden = true
            self.view.removeFromSuperview()
            self.removeFromParent()
        }
    }
}
