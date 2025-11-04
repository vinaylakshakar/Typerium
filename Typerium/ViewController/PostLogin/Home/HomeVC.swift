//
//  HomeVC.swift
//  Typerium
//
//  Created by Admin on 07/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SideMenu

enum HomeSideMenuOption : Int {
    case Layout = 0
    case Stocks = 1
    case Background = 2
    case MyPhotos = 3
}

class HomeVC: BaseVC {
    //MARK: -IBOutlet-
    @IBOutlet weak var imgProfile: UIImageView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var tableDistanceFromTop: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var statusBarView: UIView!
    @IBOutlet weak var navigationView: UIView!
    @IBOutlet weak var navGradientImage: UIImageView!
    @IBOutlet weak var searchView: UIView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var menuBtn: UIButton!
    @IBOutlet weak var createBtn: UIButton!
    @IBOutlet weak var searchBtn: UIButton!
    @IBOutlet weak var catBtn: UIButton!
    @IBOutlet weak var catLabel: UILabel!
    //MARK: -Variables-
    let tabNameArr: [String] = ["LAYOUTS".localized, "STOCKS".localized, "BACKGROUNDS".localized]//, "MY_PHOTOS".localized]
    var selecetdIndex : HomeSideMenuOption = .Layout
    
    var layoutsVM: LayoutsViewModel = LayoutsViewModel()
    var backgroundVM: BackgroundImagesViewModel = BackgroundImagesViewModel()
    var stockVM: StockImagesViewModel = StockImagesViewModel()
    var creationsVM: UserCreationsViewModel = UserCreationsViewModel()
    var isSearchOpen : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        initialSetup()
        getLayouts()
        setTheme()

        getBackgroundData(loader: false)
        getStockData(loader: false)
        _APP_MANAGER.setProfileImage(imageView: imgProfile)
        
        SideMenuManager.default.leftMenuNavigationController?.dismiss(animated: true, completion: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        getCreationsData(loader: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeStatusBar()
        self.navigationController?.delegate = nil
    }
    
    func setTheme() {
        imgProfile.image = UIImage(named: "defaultProfile")
        if let urlStr = UserInfoViewModel.profilePicUrl {
            imgProfile.sd_setImage(with: URL(string: urlStr))
        }
    }
    
    //MARK: - IBAction -
    @IBAction func showSearchView(_ sender: UIButton) {
        self.searchView.isHidden = false
        self.isSearchOpen = true
    }
    @IBAction func hideSearchView(_ sender: UIButton) {
        self.searchView.isHidden = true
        self.isSearchOpen = false
        self.backgroundVM.searchString = ""
        self.stockVM.searchString = ""
    }
    
    @IBAction func showCategory(_ sender: UIButton) {
        let category = self.storyboard?.instantiateViewController(withIdentifier: "CategoryVC") as! CategoryVC
        category.categoryVM.selectedSegment = selecetdIndex
        category.delegate = self
        if selecetdIndex == .Layout {
            category.layoutVM = layoutsVM
        } else {
            category.selectedCat = selecetdIndex == .Background ? self.backgroundVM.backgroundQueryId : selecetdIndex == .Stocks ?  self.stockVM.stokQueryId : CategoryModel(key: "", value: "")
        }
        
        self.present(category, animated: false, completion: nil)
    }
    
    @IBAction func createAction(_ sender: UIButton) {
        self.navigationController?.delegate = self
        self.navigationController?.pushViewController(self.modalController(index: 0, image: nil), animated: true)
    }
}
//MARK: - Collection Delegate and Datasource -
extension HomeVC : UICollectionViewDelegate, UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 2
        } else if section == 1 {
            if selecetdIndex == .Layout {
                return self.layoutsVM.numberOfItems()
            }else if selecetdIndex == .Background{
                return self.backgroundVM.numberOfImages
            }else if selecetdIndex == .Stocks{
                return self.stockVM.numberOfImages
            }else if selecetdIndex == .MyPhotos{
                return self.creationsVM.numberOfItems
            }
        }
        
        return 20
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeNavCell", for: indexPath) as! HomeNavCell
                cell.hideSearchBtn.addTarget(self, action: #selector(hideLargeSearchView), for: .touchUpInside)
                cell.searchBtn.addTarget(self, action: #selector(showLargeSearchView), for: .touchUpInside)
                cell.menuBtn.addTarget(self, action: #selector(leftMenuAction), for: .touchUpInside)
                cell.profileImage.isUserInteractionEnabled = true
                _APP_MANAGER.setProfileImage(imageView: cell.profileImage)
                let tap = UITapGestureRecognizer(target: self, action: #selector(self.openProfile))
                cell.profileImage.addGestureRecognizer(tap)
                cell.searchTextField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
                cell.searchTextField.text = selecetdIndex == .Background ? backgroundVM.searchString : stockVM.searchString
                if selecetdIndex == .Layout{
                    cell.setLabelValue(first: "LAYOUT_FOR".localized, second: "EVERYTHING_YOU_NEED".localized, third: "MULTIPLE_PLATFORMS_MULTIPLE_SIZE".localized)
                }else if selecetdIndex == .Background{
                    cell.setLabelValue(first: "ITS_ALL_ABOUT".localized, second: "THE_BACKGROUNDS".localized, third: "COLORS_AND_STYLES_OF_ALL_KINDS".localized)
                }else {
                    cell.setLabelValue(first: "DISCOVER".localized, second: "NEW_STOCK_IMAGES".localized, third: "THE_ONLY_LIMIT_IS_YOUR_IMAGINATION".localized)
                }
                cell.searchBtn.isHidden = selecetdIndex == .Layout ? true : false
                return cell
            } else if indexPath.row == 1 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCategoryCell", for: indexPath) as! HomeCategoryCell
                cell.catBtn.addTarget(self, action: #selector(showCategory(_:)), for: .touchUpInside)
                if selecetdIndex == .Background{
                    cell.catLabel.text = backgroundVM.backgroundQueryId.value
                    self.catLabel.text = backgroundVM.backgroundQueryId.value
//                    cell.catBtn.isHidden = false
//                    cell.catLabel.isHidden = false
//                    self.catBtn.isHidden = false
//                    self.catLabel.isHidden = false
                }else if selecetdIndex == .Stocks{
                    cell.catLabel.text = stockVM.stokQueryId.value
                    self.catLabel.text = stockVM.stokQueryId.value
                    cell.catBtn.isHidden = false
                    cell.catLabel.isHidden = false
                    self.catBtn.isHidden = false
                    self.catLabel.isHidden = false
                }else if selecetdIndex == .Layout{
                    cell.catLabel.text = layoutsVM.selectedFilter
                    self.catLabel.text = layoutsVM.selectedFilter
                    cell.catBtn.isHidden = false
                    cell.catLabel.isHidden = false
                    self.catBtn.isHidden = false
                    self.catLabel.isHidden = false
                }else{
                    cell.catLabel.text = "POPULAR"
                    self.catLabel.text = "POPULAR"
//                    cell.catBtn.isHidden = true
//                    cell.catLabel.isHidden = true
//                    self.catBtn.isHidden = true
//                    self.catLabel.isHidden = true
                }
                
                return cell
            }
            
            return UICollectionViewCell()
        } else {
            if selecetdIndex == .Layout {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LayoutCell", for: indexPath) as! LayoutCell
                cell.setCell(layoutInfoVM: self.layoutsVM.itemAtIndex(index: indexPath.row))
                return cell
            } else {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
                cell.viewMain.backgroundColor = UIColor(named: "blackClr")!
                if selecetdIndex == .Background {
                    let data = backgroundVM.itemAtIndex(indexPath.row)
                    _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.thumbnail_url)
                    cell.proView.isHidden = !backgroundVM.itemAtIndex(indexPath.row).is_premium
                }else if selecetdIndex == .Stocks {
                    cell.proView.isHidden = true
                    let data = stockVM.itemAtIndex(indexPath.row)
                    _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.previewURL ?? "")
                }else if selecetdIndex == .MyPhotos {
                    cell.proView.isHidden = true
                    let data = creationsVM.itemAtIndex(indexPath.row)
                    _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.imgUrl ?? "")
                }
                
                return cell
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if selecetdIndex == .Layout && indexPath.section == 1 {
//            let editVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "EditVC") as! EditVC
//            editVC.selectionType = .Layout
//            editVC.layOutModel = layoutsVM.itemAtIndex(index: indexPath.row)
//            self.navigationController?.pushViewController(editVC, animated: true)
            self.navigationController?.delegate = self
            self.navigationController?.pushViewController(self.modalControllerForLayoutOption(layoutInfoViewModel: layoutsVM.itemAtIndex(index: indexPath.row), image: nil), animated: true)
        } else if indexPath.section == 1 {
            self.navigationController?.delegate = self
            if selecetdIndex == .Background || selecetdIndex == .Stocks  || selecetdIndex == .MyPhotos {
//                let cell = self.collectionView.cellForItem(at: indexPath) as! ImageCell
                var url = ""
                if selecetdIndex == .Background {
                    let data = backgroundVM.itemAtIndex(indexPath.row)
                    if data.is_premium && !_APP_MANAGER.isSubscriptionActive{
                        let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
                        _APP_DELEGATE.window?.rootViewController?.present(pro, animated: true, completion: nil)
                        return
                    }
                    url = data.image_url
                }else if selecetdIndex == .Stocks {
                    let data = stockVM.itemAtIndex(indexPath.row)
                    url = data.largeImageURL ?? ""
                }else if selecetdIndex == .MyPhotos {
                    let data = creationsVM.itemAtIndex(indexPath.row)
                    url = data.imgUrl ?? ""
                }
                Utils.showLoader()
                goToEdit(urlString: url, index: indexPath.row)
                return
            }
            self.navigationController?.pushViewController(self.modalController(index: indexPath.row, image: nil), animated: true)
        }
    }
    
    func goToEdit(urlString: String, index : Int) {
        let urlVal = URL(string: urlString)
        
        if let url = urlVal{
            DispatchQueue.global().async {
                let data = try? Data(contentsOf: url) //make sure your image in this url does exist, otherwise unwrap in a if let check / try-catch
                DispatchQueue.main.async {
                    Utils.hideLoader()
                    guard data != nil else {
                        //Error in downloading image.
                        return
                    }
                    
                    let img = UIImage(data: data!)!
                    self.navigationController?.pushViewController(self.modalController(index: index, image: img), animated: true)

                }
            }
        }
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension HomeVC : UICollectionViewDelegateFlowLayout {
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if section == 0{
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        }else{
            return UIEdgeInsets(top: 5, left: 54, bottom: 5, right: 20) // margin between cells
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        
        if ((indexPath.section == 0) && (indexPath.row == 0)){
            return CGSize(width: collectionViewWidth, height: 230)
        }else if ((indexPath.section == 0) && (indexPath.row == 1)){
            return CGSize(width: collectionViewWidth, height: 54)
        }else{
            let cellWidth = (collectionViewWidth - 74)/2
            return CGSize(width: cellWidth, height: cellWidth)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat{
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return section == 0 ? 0 : 2
    }
}

//MARK: - Tableview delegate and datasource -
extension HomeVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tabNameArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HomeLeftMenuCell", for: indexPath) as! HomeLeftMenuCell
        cell.selectionStyle = .none
        cell.viewContent.transform = CGAffineTransform(rotationAngle: -(.pi/2))
        cell.viewContent.frame = CGRect(x: 0, y: 0, width: cell.frame.width, height: cell.frame.height)
        cell.lblTabName.frame = CGRect(x: 0, y: 0, width: cell.frame.height, height: cell.frame.width)
        cell.lblTabName.textAlignment = .center
        
        if selecetdIndex.rawValue == indexPath.row {
            cell.imgArrow.isHidden = false
            Utils.setInitialLabelProp(cell.lblTabName, textColor:  UIColor(named: "textClr")!, font: UIFont.boldFontOfSize(12), text: tabNameArr[indexPath.row].localized.uppercased())
        } else {
            cell.imgArrow.isHidden = true
            Utils.setInitialLabelProp(cell.lblTabName, textColor:  UIColor.white.withAlphaComponent(0.5), font: UIFont.regularFontOfSize(12), text: tabNameArr[indexPath.row].localized.uppercased())
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let title = tabNameArr[indexPath.row].uppercased()
        
        let sizeOfItem = Utils.getStringSizeForFont(font: UIFont.boldFontOfSize(12), myText: title)
        return sizeOfItem.width + 24.0
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selecetdIndex = HomeSideMenuOption(rawValue: indexPath.row) ?? .Layout
//        backgroundVM.searchString = ""
//        stockVM.searchString = ""
        searchTextField.text = selecetdIndex == .Background ? backgroundVM.searchString : stockVM.searchString
        tableView.reloadData()
        collectionView.reloadData()
        searchBtn.isHidden = selecetdIndex == .Layout ? true : false
    }
    
}

//MARK: - UIScrollViewDelegate -
extension HomeVC : UIScrollViewDelegate{
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        setTableViewWithScroll(scrollView)
        
        let collectionOffset = collectionView.contentOffset.y
        if collectionOffset > 140 {
            UIView.animate(withDuration: 0.0) {
                self.navigationView.isHidden = false
                self.statusBarView.isHidden = self.navigationView.isHidden
                self.navigationView.alpha = 1.0
                self.statusBarView.alpha = self.navigationView.alpha
                self.searchView.isHidden = !self.isSearchOpen
                if self.selecetdIndex == .Background{
                    self.searchTextField.text = self.backgroundVM.searchString
                }else if self.selecetdIndex == .Stocks{
                    self.searchTextField.text = self.stockVM.searchString
                }
            }
        }else{
            UIView.animate(withDuration: 0.0) {
                self.navigationView.isHidden = true
                self.statusBarView.isHidden = self.navigationView.isHidden
                self.navigationView.alpha = 0
                self.statusBarView.alpha = self.navigationView.alpha
                if let cell = self.collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? HomeNavCell{
                    cell.searchView.isHidden = !self.isSearchOpen
                    if self.selecetdIndex == .Background{
                        cell.searchTextField.text = self.backgroundVM.searchString
                    }else if self.selecetdIndex == .Stocks{
                        cell.searchTextField.text = self.stockVM.searchString
                    }
                }
            }
        }
    }
    
    func setTableViewWithScroll(_ scrollView: UIScrollView) {
        var heightFromTop = CGFloat(185)
        let collectionOffset = collectionView.contentOffset.y
        heightFromTop = heightFromTop - collectionOffset
        if heightFromTop > 16 {
            tableDistanceFromTop.constant = CGFloat(heightFromTop)
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if ((collectionView.contentOffset.y + collectionView.frame.size.height) >= collectionView.contentSize.height)
        {
            if  stockVM.stockData.has_more && !stockVM.isDataLoading && selecetdIndex == .Stocks
            {
                stockVM.stokPageNumber = stockVM.stokPageNumber + 1
                getStockData(loader: false)
            }else if backgroundVM.backgrounData.has_more && !backgroundVM.isDataLoading && selecetdIndex == .Background{
                 backgroundVM.backgroundPageNumber = backgroundVM.backgroundPageNumber + 1
                getBackgroundData(loader: false)
            }
        }
    }
}

//MARK: - Private Functions -
private extension HomeVC {
    func registerCell() {
        collectionView.register(UINib(nibName: "HomeNavCell", bundle: Bundle.main), forCellWithReuseIdentifier: "HomeNavCell")
        collectionView.register(UINib(nibName: "HomeCategoryCell", bundle: Bundle.main), forCellWithReuseIdentifier: "HomeCategoryCell")
        collectionView.register(UINib(nibName: "ImageCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ImageCell")
        collectionView.register(UINib(nibName: "LayoutCell", bundle: Bundle.main), forCellWithReuseIdentifier: "LayoutCell")
        
        tableView.register(UINib(nibName: "HomeLeftMenuCell", bundle: Bundle.main), forCellReuseIdentifier: "HomeLeftMenuCell")
        tableView.bounces = false
        tableView.separatorColor = .clear
    }
    
    func initialSetup() {
        navGradientImage.image = UIImage(named: "divider")//Utils.getGradientColor()
        searchTextField.attributedPlaceholder = NSAttributedString(string: "Search...",
                                                                   attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
        createBtn.imageEdgeInsets = UIEdgeInsets(top: -20, left: -20, bottom: -28, right: -20)
        searchTextField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(openProfile))
        self.imgProfile.isUserInteractionEnabled = true
        self.imgProfile.addGestureRecognizer(tap)
    }
    
    func getLayouts() {
        if layoutsVM.numberOfItems() == 0 {
            Utils.showLoader()
        }
        
        self.layoutsVM.getAllLayouts { (isSuccess) in
            DispatchQueue.main.async {
                Utils.hideLoader()
                self.collectionView.reloadData()
            }
        }
    }
    
    @objc func showLargeSearchView() {
        if let cell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? HomeNavCell{
            cell.searchView.isHidden = false
            self.isSearchOpen = true
            
        }
    }
    
    @objc func hideLargeSearchView(){
        if let cell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? HomeNavCell{
            cell.searchView.isHidden = true
            cell.searchTextField.resignFirstResponder()
            self.isSearchOpen = false
            self.backgroundVM.searchString = ""
            self.stockVM.searchString = ""
        }
    }
    
    @objc func leftMenuAction() {
        self.present(SideMenuManager.default.leftMenuNavigationController ?? UINavigationController(), animated: true, completion: nil)
    }
    
    @IBAction func openLeftMenu(_ sender: UIButton) {
        self.present(SideMenuManager.default.leftMenuNavigationController ?? UINavigationController(), animated: true, completion: nil)
    }
    
    @objc func openProfile(){
        let profile = UIStoryboard(name: AppStoryboard.Profile.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "ProfileVC") as! ProfileVC
        self.navigationController?.pushViewController(profile, animated: true)
    }
}

extension HomeVC : UIViewControllerTransitioningDelegate, UINavigationControllerDelegate{
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: false)
    }
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: true)
    }
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: operation == .push)
    }
    
    func modalController(index : Int, image : UIImage?) -> UIViewController {
        let selectionVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LayoutSelectionVC") as! LayoutSelectionVC
        selectionVC.modalPresentationStyle = .custom
        selectionVC.transitioningDelegate = self
        if selecetdIndex == .Layout {
            selectionVC.imageForLayout = nil
        }else if selecetdIndex == .Background {
            selectionVC.imageForLayout = image
        }else{
            selectionVC.imageForLayout = image
        }
        return selectionVC
    }
    
    func modalControllerForLayoutOption(layoutInfoViewModel : LayoutInfoViewModel, image : UIImage?) -> UIViewController {
        let selectionVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LayoutOptionVC") as! LayoutOptionVC
        selectionVC.modalPresentationStyle = .custom
        selectionVC.transitioningDelegate = self
        selectionVC.selectionType = .Color
        selectionVC.selectedLayoutModel = layoutInfoViewModel
        return selectionVC
    }
    
    func pushPopAnimatorForPresentation(presenting : Bool) -> UIViewControllerAnimatedTransitioning {
        let animator : PushPopAnimator  = PushPopAnimator()
        animator.isPresenting = presenting;
        return animator;
    }
    
    func getBackgroundData(loader : Bool) {
       backgroundVM.getHomeAsset (loader: loader, success: { (json) in
            self.collectionView.reloadSections(IndexSet(integer: 1))
        })
    }
    
    func getStockData(loader : Bool) {
        stockVM.getHomeAsset (loader: loader, success: { (json) in
            self.collectionView.reloadSections(IndexSet(integer: 1))
        })
    }
    
    func getCreationsData(loader : Bool) {
        creationsVM.getCreations { (isSuccess, messageStr) in
            self.collectionView.reloadSections(IndexSet(integer: 1))
        }
    }
}

extension HomeVC: UITextFieldDelegate, CategoryVCDelegate {
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        if selecetdIndex == .Stocks{
            if text.isEmpty  && (text.count < 3)  {
                stockVM.stockIsCategory = true
                stockVM.stokPageNumber = 1
                //            stockVM.stokQueryId = "2"
                getStockData(loader: false)
                
            }else if (text.count >= 3){
                stockVM.stockIsCategory = false
                stockVM.stokPageNumber = 1
                stockVM.searchString = text.lowercased()
                getStockData(loader: false)
            }
        }else if selecetdIndex == .Background{
            if text.isEmpty && (text.count < 3) {
                backgroundVM.backgroundIsCategory = true
                backgroundVM.backgroundPageNumber = 1
                //            stockVM.stokQueryId = "2"
                getBackgroundData(loader: false)
            }else if (text.count >= 3) {
                backgroundVM.backgroundIsCategory = false
                backgroundVM.backgroundPageNumber = 1
                backgroundVM.searchString = text.lowercased()
                getBackgroundData(loader: false)
            }
        }
    }
    
    func getSelectedSegment(type: HomeSideMenuOption, selectedVal: String) {
        if type == .Layout {
            if selectedVal == "All"{
                layoutsVM.layouts = layoutsVM.layoutsCopy
            } else {
                layoutsVM.layouts = layoutsVM.layoutsCopy.filter({$0.key == selectedVal})
            }
            
            collectionView.reloadData()
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.view.endEditing(true)
        return true
    }
    
    func getCategoryData(catModel: CategoryModel) {
        if selecetdIndex == .Background {
            backgroundVM.backgroundIsCategory = true
            backgroundVM.backgroundPageNumber = 1
            backgroundVM.backgroundQueryId = catModel
            self.collectionView.reloadData()
            self.catLabel.text = backgroundVM.backgroundQueryId.value
            getBackgroundData(loader: true)
        } else {
            stockVM.stockIsCategory = true
            stockVM.stokPageNumber = 1
            stockVM.stokQueryId = catModel
            self.collectionView.reloadData()
            self.catLabel.text = stockVM.stokQueryId.value
            getStockData(loader: true)
        }
    }
}

