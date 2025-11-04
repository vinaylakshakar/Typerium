//
//  EditCategoryVC.swift
//  Typerium
//
//  Created by Admin on 03/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol EditCategoryVCProtocol {
    func openSelectedCategory()
    func getCategoryData(catModel : CategoryModel)
    
}

extension EditCategoryVCProtocol{
    func openSelectedCategory(){}
    func getCategoryData(catModel : CategoryModel){}
}

class EditCategoryVC: UIViewController {
    //MARK: - IBOutlet -
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    var delegate : EditCategoryVCProtocol?
    var categoryVM = CategoryVM()
    var selectionType : EditSelectionType = .Layout
    var selectedCat = CategoryModel(key: "", value: "")
    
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
extension EditCategoryVC : UITableViewDelegate, UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 2
        }
        if selectionType == .Background {
            return categoryVM.getNumberOfRows(selectedSegment: .Background)
        } else if selectionType == .Stock {
            return categoryVM.getNumberOfRows(selectedSegment: .Stocks)
        } else {
            return categoryVM.getNumberOfRows(selectedSegment: .Layout)
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            if indexPath.row == 0{
                let cell = tableView.dequeueReusableCell(withIdentifier: "SearchCell", for: indexPath) as! SearchCell
                cell.selectionStyle = .none
                return cell
            }else{
                let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
                cell.gradientImage.isHidden = false
                cell.tickImage.isHidden = false
                cell.title.font = UIFont.boldFontOfSize(17)
                cell.title.text =  selectedCat.value
                cell.selectionStyle = .none
                return cell
            }
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.gradientImage.isHidden = true
            cell.tickImage.isHidden =  true
            cell.title.font =  UIFont.regularFontOfSize(15)
            if selectionType == .Background{
                cell.title.text = categoryVM.itemAtIndex(index: indexPath.row, selectedSegment : .Background).value
            }else if selectionType == .Stock{
                cell.title.text = categoryVM.itemAtIndex(index: indexPath.row, selectedSegment : .Stocks).value
            }
            cell.selectionStyle = .none
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return  70
        }else{
            return 46
        }
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.005
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cat: HomeSideMenuOption = selectionType == .Background ? .Background : selectionType == .Stock ? .Stocks : .Layout
        delegate?.getCategoryData(catModel: categoryVM.itemAtIndex(index: indexPath.row, selectedSegment : cat))
        self.dismiss(animated: false, completion: nil)
    }
    
}
//MARK: - Private Functions -
private extension EditCategoryVC{
    func registerCell() {
        tableView.register(UINib(nibName: "SearchCell", bundle: Bundle.main), forCellReuseIdentifier: "SearchCell")
        tableView.register(UINib(nibName: "CategoryCell", bundle: Bundle.main), forCellReuseIdentifier: "CategoryCell")
    }
    
    func initialSetup() {
        mainView.layer.cornerRadius = 30
        mainView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        getCategoryData()
    }
    
    func getCategoryData() {
        categoryVM.getCategoryAsset { (json) in
            self.tableView.reloadSections(IndexSet(integer: 1), with: .none)
        }
    }
}
