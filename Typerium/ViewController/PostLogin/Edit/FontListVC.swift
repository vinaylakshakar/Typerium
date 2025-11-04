//
//  FontListVC.swift
//  Typerium
//
//  Created by Admin on 08/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SwiftyJSON
protocol FontListProtocol {
    func goToFontCategory()
    func getSelectedFont(name : String)
}

extension FontListProtocol{
    func goToFontCategory(){}
    func getSelectedFont(name : String){}
}

class FontListVC: UIViewController {
    //MARK: - IBOutlet -
       @IBOutlet weak var tableView: UITableView!
       @IBOutlet weak var mainView: UIView!
    var fontsList = ["","HelveticaNeue", "F37Ginger"]
    var fontStyle = ["","HelveticaNeue", "F37Ginger"]
    var masterFontList = [String]()
    var selectedFontIndex = 0
    var selectedFont = "F37Ginger"
    var searchString = ""
    
    var delegate : FontListProtocol?
       
       override func viewDidLoad() {
           super.viewDidLoad()
        let sortedArray =  FontManager.fonts.sorted { ($0["displayName"] as? String ?? "").lowercased() < ($1["displayName"] as? String ?? "").lowercased() }
        fontsList = sortedArray.map({JSON($0["displayName"] ?? "").stringValue})
        fontsList.insert("", at: 0)
        fontStyle = sortedArray.map({JSON($0["style"] ?? "").stringValue})
        fontStyle.insert("", at: 0)
        
        
        tableView.reloadData()
           registerCell()
           initialSetup()
       }
       //MARK: - IBAction -
       @IBAction func closeAction(_ sender: UIButton) {
           self.dismiss(animated: false, completion: nil)
       }
       
}
//MARK: - Tableview Delegate and Datasource -
extension FontListVC : UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 2 : fontsList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            if indexPath.row == 0{
                let cell = tableView.dequeueReusableCell(withIdentifier: "SearchCell", for: indexPath) as! SearchCell
                cell.selectionStyle = .none
                cell.searchTextField.delegate = self
                cell.searchTextField.text = searchString
                return cell
            }else{
                let cell = tableView.dequeueReusableCell(withIdentifier: "ButtonCell", for: indexPath) as! ButtonCell
                cell.catBtn.addTarget(self, action: #selector(fontCategoyAction), for: .touchUpInside)
                cell.selectionStyle = .none
                return cell
            }
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.gradientImage.isHidden = indexPath.row == 0 ? false : true
            cell.tickImage.isHidden = indexPath.row == 0 ? false : true
            let selectedFontStyle = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == selectedFont})
            if let fontDic = selectedFontStyle.first{
                cell.title.font = indexPath.row == 0 ? UIFont(name: fontDic["style"] as! String, size: 24) : UIFont(name: fontStyle[indexPath.row], size: 20)
            }else{
                cell.title.font = indexPath.row == 0 ? UIFont.boldFontOfSize(17) : UIFont(name: fontStyle[indexPath.row], size: 20)
            }
            if let fontDic = selectedFontStyle.first , indexPath.row == 0{
                cell.proView.isHidden = !(fontDic["isPro"] as! Bool)
            }else{
                let isProArr = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == fontsList[indexPath.row]})
                if let isProDic = isProArr.first{
                    cell.proView.isHidden = !(isProDic["isPro"] as! Bool)
                }else{
                    cell.proView.isHidden = true
                }
            }
            
            cell.title.text = indexPath.row == 0 ? selectedFont : fontsList[indexPath.row]
            cell.selectionStyle = .none
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            if indexPath.row == 0{
                return 70
            }else{
                return 46
            }
            
        }else{
             if indexPath.row == 0{
                return 80
            } else{
                return 46
            }
        }
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.005
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard indexPath.row != 0 else {
            return
        }
        let selectedFontStyle = FontManager.fonts.filter({JSON($0["displayName"] ?? "").stringValue == fontsList[indexPath.row]})
        if let fontDic = selectedFontStyle.first,(fontDic["isPro"] as! Bool) && !_APP_MANAGER.isSubscriptionActive{
            self.dismiss(animated: true, completion: nil)
            let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
            _APP_DELEGATE.window?.rootViewController?.present(pro, animated: true, completion: nil)
            
            return
        }
        
        selectedFontIndex = indexPath.row
        delegate?.getSelectedFont(name: fontsList[selectedFontIndex])
        self.dismiss(animated: true, completion: nil)
    }
    
}
//MARK: - Private Functions -
private extension FontListVC{
    func registerCell() {
        tableView.register(UINib(nibName: "SearchCell", bundle: Bundle.main), forCellReuseIdentifier: "SearchCell")
        tableView.register(UINib(nibName: "CategoryCell", bundle: Bundle.main), forCellReuseIdentifier: "CategoryCell")
        tableView.register(UINib(nibName: "ButtonCell", bundle: Bundle.main), forCellReuseIdentifier: "ButtonCell")
    }
    
    func initialSetup() {
        mainView.layer.cornerRadius = 30
        mainView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        masterFontList = fontsList
    }
    
    @objc func fontCategoyAction() {
        self.dismiss(animated: true, completion: nil)
        self.delegate?.goToFontCategory()
    }
}

extension FontListVC : UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        if updatedText.isEmpty{
            fontsList =  masterFontList
            searchString = updatedText
        }else{
            fontsList =  masterFontList.filter({$0.lowercased().contains(updatedText.lowercased())})
            fontsList.insert("", at: 0)
            searchString = updatedText
        }
        tableView.reloadSections(IndexSet(integer: 1), with: .none)
        return true
    }
}
