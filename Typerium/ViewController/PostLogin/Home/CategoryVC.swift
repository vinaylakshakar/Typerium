//
//  CategoryVC.swift
//  Typerium
//
//  Created by Admin on 08/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol CategoryVCDelegate {
    func getCategoryData(catModel : CategoryModel)
    func getSelectedSegment(type : HomeSideMenuOption, selectedVal : String)
}

class CategoryVC: UIViewController {
    //MARK: - IBOutlet -
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    
    var categoryVM = CategoryVM()
    var selectedCat = CategoryModel(key: "", value: "")
    var delegate : CategoryVCDelegate?
    var layoutVM : LayoutsViewModel!
    var searchString = ""
    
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
extension CategoryVC : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return 2
        }
        if categoryVM.selectedSegment == .Layout{
            return layoutVM.getFilterCount()
        }else{
            return categoryVM.getNumberOfRows(selectedSegment: categoryVM.selectedSegment)
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "SearchCell", for: indexPath) as! SearchCell
                cell.selectionStyle = .none
                cell.searchTextField.delegate = self
                return cell
            } else {
                let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
                cell.gradientImage.isHidden = false
                cell.tickImage.isHidden = false
                cell.title.font = UIFont.boldFontOfSize(17)
                if categoryVM.selectedSegment == .Layout{
                    cell.title.text = layoutVM.selectedFilter
                }else{
                    cell.title.text =  selectedCat.value
                }
                cell.imageWidth.constant = 0
                cell.titleLeading.constant = 4
                cell.selectionStyle = .none
                return cell
            }
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
            cell.gradientImage.isHidden =  true
            cell.tickImage.isHidden = true
            cell.title.font =  UIFont.regularFontOfSize(15)
            cell.selectionStyle = .none
             if (categoryVM.selectedSegment == .Background || categoryVM.selectedSegment == .Stocks){
                cell.title.text =   categoryVM.itemAtIndex(index: indexPath.row, selectedSegment: categoryVM.selectedSegment).value
                cell.imageWidth.constant = 0
                cell.titleLeading.constant = 4
             }else if categoryVM.selectedSegment == .Layout{
                cell.titleLeading.constant = 17
                cell.title.text = layoutVM.filterItemAtIndex(index: indexPath.row).keys.first
                let url = layoutVM.filterItemAtIndex(index: indexPath.row).values.first
                if indexPath.row == 0{
                    cell.cellImage.image = UIImage(named: "all")
                }else{
                _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: url ?? "")
                }
                cell.imageWidth.constant = 20
            }
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if (categoryVM.selectedSegment == .Background || categoryVM.selectedSegment == .Stocks) {
            delegate?.getCategoryData(catModel: categoryVM.itemAtIndex(index: indexPath.row, selectedSegment: categoryVM.selectedSegment))
            self.dismiss(animated: true, completion: nil)
        } else if categoryVM.selectedSegment == .Layout {
            layoutVM.selectedFilter = layoutVM.filterItemAtIndex(index: indexPath.row).keys.first ?? ""
            delegate?.getSelectedSegment(type: .Layout, selectedVal: layoutVM.selectedFilter)
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if  indexPath.section == 0 {
            if indexPath.row == 1 {
                return 80
            } else {
                return categoryVM.selectedSegment == .Layout ? 0 : 70
            }
        } else {
            return 46
        }
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView(frame: .zero)
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.005
    }
    
}
//MARK: - Private Functions -
private extension CategoryVC{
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
            self.tableView.reloadData()
        }
    }
    
}

extension CategoryVC : UITextFieldDelegate{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        if updatedText.isEmpty{
            if categoryVM.selectedSegment == .Stocks{
                categoryVM.stock = categoryVM.masterCategory
            }else{
                categoryVM.background = categoryVM.masterCategory
            }
            searchString = updatedText
        }else{
            if categoryVM.selectedSegment == .Stocks{
                categoryVM.stock = categoryVM.masterCategory.filter({$0.value.lowercased().contains(updatedText.lowercased())})
            }else{
                categoryVM.background = categoryVM.masterCategory.filter({$0.value.lowercased().contains(updatedText.lowercased())})
            }
            searchString = updatedText
        }
        tableView.reloadSections(IndexSet(integer: 1), with: .none)
        return true
    }
}
