//
//  FontCategoryVC.swift
//  Typerium
//
//  Created by Admin on 08/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class FontCategoryVC: UIViewController {
    //MARK: - IBOutlet -
       @IBOutlet weak var tableView: UITableView!
       @IBOutlet weak var mainView: UIView!
       var delegate : EditCategoryVCProtocol?
       var selectionType : EditSelectionType = .Layout
       
       override func viewDidLoad() {
           super.viewDidLoad()
           registerCell()
           initialSetup()
       }
       //MARK: - IBAction -
       @IBAction func closeAction(_ sender: UIButton) {
           self.dismiss(animated: false, completion: nil)
       }
       
}


//MARK: - Tableview Delegate and Datasource -
extension FontCategoryVC : UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 1 : 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 && selectionType == .Stock{
            let cell = tableView.dequeueReusableCell(withIdentifier: "SearchCell", for: indexPath) as! SearchCell
            cell.selectionStyle = .none
            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.gradientImage.isHidden = indexPath.row == 0 ? false : true
            cell.tickImage.isHidden = indexPath.row == 0 ? false : true
            cell.title.font = indexPath.row == 0 ? UIFont.boldFontOfSize(17) : UIFont.regularFontOfSize(15)
            cell.title.text = indexPath.row == 0 ? "All" : "Effects"
            cell.selectionStyle = .none
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return selectionType == .Stock ? 70 : 0
        }else{
            if indexPath.row == 0 {
                return 70
            }else{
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
        self.dismiss(animated: false, completion: nil)
        delegate?.openSelectedCategory()
    }
    
}
//MARK: - Private Functions -
private extension FontCategoryVC{
    func registerCell() {
        tableView.register(UINib(nibName: "SearchCell", bundle: Bundle.main), forCellReuseIdentifier: "SearchCell")
        tableView.register(UINib(nibName: "CategoryCell", bundle: Bundle.main), forCellReuseIdentifier: "CategoryCell")
    }
    
    func initialSetup() {
        mainView.layer.cornerRadius = 30
        mainView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }
    
}
