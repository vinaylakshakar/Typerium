//
//  MenuVC.swift
//  Typerium
//
//  Created by Admin on 19/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SideMenu

class MenuVC: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var pushedView: UIView!
    var selectedIndex = 0
    
    var placeHolder = [["imageName": "Home", "displayName": "HOME".localized], ["imageName": "Profile", "displayName": "PROFILE".localized], ["imageName": "YourDesign", "displayName": "YOUR_DESIGNS".localized], ["imageName": "Settings", "displayName": "SETTINGS".localized], ["imageName": "Logout", "displayName": "LOG_OUT".localized]]
    
    override func viewDidLoad() {
        super.viewDidLoad()

        registerCell()
        pushedView.isHidden = true
        pushedView.alpha = 0
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        tableView.reloadData()
    }
}

extension MenuVC : UITableViewDelegate, UITableViewDataSource{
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
            guard selectedIndex != indexPath.row else {
                self.dismiss(animated: true, completion: nil)
                return
            }
            let home = UIStoryboard(name: AppStoryboard.Home.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "HomeVC")  as! HomeVC
            self.navigationController?.pushViewController(home, animated: true)
            selectedIndex = 0
        case 1,2:
            guard selectedIndex != indexPath.row else {
                self.dismiss(animated: true, completion: nil)
                return
            }
            let profile = UIStoryboard(name: AppStoryboard.Profile.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "ProfileVC") as! ProfileVC
            self.navigationController?.pushViewController(profile, animated: true)
            selectedIndex = 1
        case 3:
            guard selectedIndex != indexPath.row else {
                self.dismiss(animated: true, completion: nil)
                return
            }
            let setting = self.storyboard?.instantiateViewController(withIdentifier: "SettingsVC") as! SettingsVC
            pushedView.addSubview(setting.view)
            addChild(setting)
            pushedView.isHidden = false
            UIView.animate(withDuration: 0.5) {
                self.pushedView.alpha = 1
            }
        case 4:
            _APP_MANAGER.logoutUser()
        default:
            print("didSelectRowAt")
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = Bundle.main.loadNibNamed("MenuUserHeader", owner: nil, options: nil)?.first as! MenuUserHeader
        
        headerView.lblUsername.numberOfLines = 0
        headerView.lblUsername.text = "\(UserInfoViewModel.firstName) \(UserInfoViewModel.lastName)"
        if UserInfoViewModel.firstName.isEmpty {
            headerView.lblUsername.text = UserInfoViewModel.email
        }
        
        _APP_MANAGER.setProfileImage(imageView: headerView.imgUser)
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

private extension MenuVC {
    func registerCell() {
        tableView.register(UINib(nibName: "MenuCell", bundle: Bundle.main), forCellReuseIdentifier: "MenuCell")
    }
    
    @IBAction func dismissAction(sender : UIButton){
        SideMenuManager.default.leftMenuNavigationController?.dismiss(animated: true, completion: nil)
    }
}
