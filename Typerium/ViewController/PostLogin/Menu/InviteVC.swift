//
//  InviteVC.swift
//  Typerium
//
//  Created by Admin on 19/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class InviteVC: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    var placeHolder = [["imageName": "InviteViaEmail", "displayName": "INVITE_VIA_EMAIL".localized], ["imageName": "InviteVia", "displayName": "INVITE_VIA".localized]]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    
}

extension InviteVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return placeHolder.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuCell", for: indexPath) as! MenuCell
        let rowInfo = placeHolder[indexPath.row]
        cell.titleLbl.text = rowInfo["displayName"]
        cell.icon.image = UIImage(named: rowInfo["imageName"]!)
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        switch indexPath.row {
        case 0:
            let inviteOp = self.storyboard?.instantiateViewController(withIdentifier: "InviteOptionsVC") as! InviteOptionsVC
            inviteOp.inviteType = .Email
            self.navigationController?.present(inviteOp, animated: true, completion: nil)
        case 1:
            let inviteOp = self.storyboard?.instantiateViewController(withIdentifier: "InviteOptionsVC") as! InviteOptionsVC
            inviteOp.inviteType = .Other
            self.navigationController?.present(inviteOp, animated: true, completion: nil)
        default:
            break
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = Bundle.main.loadNibNamed("TitleHeader", owner: nil, options: nil)?.first as! TitleHeader
        let loginStr = "INVITE_FRIENDS".localized
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: loginStr)
        attributedString.setColorForText(textForAttribute: loginStr, withColor: .white)
        attributedString.setColorForText(textForAttribute: "FRIENDS".localized, withColor: UIColor(named: "textClr")!)
        
        headerView.titleLbl.attributedText = attributedString
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 150
    }
    
}

private extension InviteVC {
    func registerCell() {
        tableView.register(UINib(nibName: "MenuCell", bundle: Bundle.main), forCellReuseIdentifier: "MenuCell")
    }
    
    @IBAction func dismissAction(sender : UIButton){
        UIView.animate(withDuration: 0.5, delay: 0, options: .curveEaseInOut, animations: {
            (self.parent as! SettingsVC).pushedView.alpha = 0
        }) { (complete) in
            (self.parent as! SettingsVC).pushedView.isHidden = true
            self.view.removeFromSuperview()
            self.removeFromParent()
        }
    }
}
