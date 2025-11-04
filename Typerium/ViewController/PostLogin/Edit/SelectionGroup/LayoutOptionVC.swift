//
//  LayoutOptionVC.swift
//  Typerium
//
//  Created by Sourav Mishra on 26/11/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import CropViewController

protocol LayoutOptionProtocol {
    func openCategory(editSectionType : EditSelectionType)
    func getSelectedAsset(editSectionType : EditSelectionType, colorHex : String?, image : UIImage?,editCategory : EditCategory)
}

extension LayoutOptionProtocol{
    func openCategory(editSectionType : EditSelectionType){}
    func getSelectedAsset(editSectionType : EditSelectionType, colorHex : String?, image : UIImage?,editCategory : EditCategory){}
}

class LayoutOptionVC: BaseVC {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var btnHeight: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var categorybtn: UIButton!
    @IBOutlet weak var colourBtn: UIButton!
    @IBOutlet weak var backgroundBtn: UIButton!
    @IBOutlet weak var stockBtn: UIButton!
    @IBOutlet weak var dropDownImage: UIImageView!
    @IBOutlet weak var gradientView: TPGradientView!
    @IBOutlet weak var titleLabel: UILabel!
    var imageForLayout : UIImage? = nil
    var editType : EditCategory = .Background
    var editInfo : EditInfoModel?
    var isEditImage = false
    
    var selectionType : EditSelectionType = .Layout
    var delegate : LayoutSelectionVCProtocol?
    
    var layoutsVM: LayoutsViewModel = LayoutsViewModel()
    var backgroundVM: BackgroundImagesViewModel = BackgroundImagesViewModel()
    var stockVM: StockImagesViewModel = StockImagesViewModel()
    var croppingStyle = CropViewCroppingStyle.default
    var layoutSize : CGSize!
    var selectedLayoutModel : LayoutInfoViewModel!
    
    var colorSet = ["#000000", "#3f4046", "#696a6e", "#a7a8aa", "#c6c6c7",
                    "#ffffff", "#f4f4f4", "#e8e9e9", "#e4e4e5", "#dededf",
                    "#cd322b", "#b12b27", "#962624", "#5e1d20", "#39181e",
                    "#d48637", "#b87632", "#9b652e", "#624425", "#3c2d21",
                    "#e3de4f", "#c4c046", "#a6a33e", "#68672f", "#3f3f26",
                    "#73de43", "#62bf3c", "#53a337", "#34662b", "#213e23",
                    "#72dfe2", "#62c0c5", "#53a4a8", "#34676c", "#213e45",
                    "#3d7cd6", "#366dbb", "#2e5e9f", "#224067", "#1a2b43",
                    "#2040dc", "#1e39bf", "#1c34a3", "#19276a", "#171f44",
                    "#8948dc", "#7740c0", "#6639a3", "#432a6a", "#2c2044",
                    "#ce4fdd", "#b346c1", "#973da4", "#5f2c6b", "#3a2044"]
                    
    var masterColorSet = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        initialSetup()
        masterColorSet = colorSet
        if selectionType == .Background || selectionType == .Stock{
            categorybtn.isHidden = false
            dropDownImage.isHidden = false
            btnHeight.constant = 30
            if selectionType == .Background{
                getBackgroundData(loader: true)
                categorybtn.setTitle(backgroundVM.backgroundQueryId.value, for: .normal)
            }else{
                getStockData(loader: true)
                categorybtn.setTitle(stockVM.stokQueryId.value, for: .normal)
            }
        }
        
        if layoutSize == nil{
            setLayout()
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        topConstraint.constant = 60
        UIView.animate(withDuration: 0.4) {
            self.view.alpha = 1
            self.view.layoutIfNeeded()
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
       
    }
    
    @IBAction func closeAction(sender : UIButton){
        topConstraint.constant = 700
        UIView.animate(withDuration: 0.4) {
            self.view.layoutIfNeeded()
        } completion: { (completed) in
            if self.delegate is EditVC{
                self.dismiss(animated: false, completion: nil)
            }else{
                self.navigationController?.popViewController(animated: false)
            }
        }
    }
    
    @IBAction func categoryAction(_ sender: UIButton) {
        let category = self.storyboard?.instantiateViewController(withIdentifier: "EditCategoryVC") as! EditCategoryVC
        category.delegate = self
        category.selectionType = selectionType
        category.selectedCat = selectionType == .Background ? self.backgroundVM.backgroundQueryId : selectionType == .Stock ?  self.stockVM.stokQueryId : CategoryModel(key: "", value: "")
        self.present(category, animated: false, completion: nil)
    }
    
    @IBAction func colourAction(_ sender: UIButton) {
        selectionType = .Color
        collectionView.reloadData()
        colourBtn.isSelected = true
        backgroundBtn.isSelected = false
        stockBtn.isSelected = false
    }
    
    @IBAction func stockAction(_ sender: UIButton) {
        selectionType = .Stock
        collectionView.reloadData()
        getStockData(loader: true)
        colourBtn.isSelected = false
        backgroundBtn.isSelected = false
        stockBtn.isSelected = true
    }
    
    @IBAction func backgroundAction(_ sender: UIButton) {
        selectionType = .Background
        collectionView.reloadData()
        getBackgroundData(loader: true)
        colourBtn.isSelected = false
        backgroundBtn.isSelected = true
        stockBtn.isSelected = false
    }
}

//MARK: - Collection Delegate and Datasource -
extension LayoutOptionVC : UICollectionViewDelegate, UICollectionViewDataSource{
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if selectionType == .Layout {
            return self.layoutsVM.numberOfItems()
        } else if selectionType == .Background {
            return backgroundVM.numberOfImages
        } else if selectionType == .Stock {
            return stockVM.numberOfImages
        }
        
        return colorSet.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if selectionType == .Color || selectionType == .Shadow || selectionType == .gradientEndColor || selectionType == .gradientStartColor {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ColorCell", for: indexPath) as! ColorCell
            cell.colorView.backgroundColor = UIColor(hexString: colorSet[indexPath.row])
            return cell
        } else if selectionType == .Background || selectionType == .Stock {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCell", for: indexPath) as! ImageCell
            cell.viewMain.backgroundColor = UIColor(named: "textFieldBackClr")!
            if selectionType == .Background {
                let data = backgroundVM.itemAtIndex(indexPath.row)
                _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.thumbnail_url)
                cell.proView.isHidden = !backgroundVM.itemAtIndex(indexPath.row).is_premium
            } else {
                let data = stockVM.itemAtIndex(indexPath.row)
                _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.previewURL ?? "")
                cell.proView.isHidden = true
            }
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "LayoutCell", for: indexPath) as! LayoutCell
            cell.setCell(layoutInfoVM: self.layoutsVM.itemAtIndex(index: indexPath.row))
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if selectionType == .Color{
            let editVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "EditVC") as! EditVC
            editVC.selectionType = .Layout
            editVC.layOutModel = selectedLayoutModel
            editVC.selectedColor =  colorSet[indexPath.row]
            self.navigationController?.pushViewController(editVC, animated: true)
        }else{
            if selectionType == .Background {
                if backgroundVM.itemAtIndex(indexPath.row).is_premium && !_APP_MANAGER.isSubscriptionActive{
                    let pro = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "SubscribeProFeatureVC")  as! SubscribeProFeatureVC
                    self.present(pro, animated: true, completion: nil)
                    return
                }
            }
            var url = ""
            if self.selectionType == .Background {
                let data = self.backgroundVM.itemAtIndex(indexPath.row)
                url = data.image_url
            }else if self.selectionType == .Stock {
                let data = self.stockVM.itemAtIndex(indexPath.row)
                url = data.largeImageURL ?? ""
            }
            
            Utils.getImage(urlString: url) { (img) in
//                self.closeAction(sender: UIButton())
                delay(0.5) {
                    self.cropImage(image: img ?? UIImage(), layout: self.layoutSize)
                }
            }
        }
    }
    
    func setLayout() {
        let usableWidth = UIScreen.main.bounds.size.width - 0//40
        let usableHeight = UIScreen.main.bounds.size.height - 200 // 32
        var finalWidth: CGFloat = 0
        var finalHeight: CGFloat = 0
        var scale: CGFloat = 0
        
        if let h = selectedLayoutModel.layoutInfo.height, let w = selectedLayoutModel.layoutInfo.width {
            if h > w {
                finalHeight = usableHeight
                scale = (finalHeight/CGFloat(h))
                finalWidth = CGFloat(w) * scale
                
                if finalWidth > usableWidth {
                    finalWidth = usableWidth
                    scale = (finalWidth/CGFloat(w))
                    finalHeight = CGFloat(h) * scale
                }
            } else {
                finalWidth = usableWidth
                scale = (finalWidth/CGFloat(w))
                finalHeight = CGFloat(h) * scale
                
                if finalHeight > usableHeight {
                    finalHeight = usableHeight
                    scale = (finalHeight/CGFloat(h))
                    finalWidth = CGFloat(w) * scale
                }
            }
        }
        
        
        let newSize = CGSize(width: finalWidth, height: finalHeight)
        self.layoutSize = newSize
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension LayoutOptionVC : UICollectionViewDelegateFlowLayout
{
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
            return UIEdgeInsets(top: 5, left: 20, bottom: 5, right: 20)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        if selectionType == .Color || selectionType == .Shadow || selectionType == .gradientEndColor || selectionType == .gradientStartColor{
            let cellWidth = (collectionViewWidth - 62)/5
            return CGSize(width: cellWidth, height: cellWidth)
        }else if selectionType == .Background || selectionType == .Stock{
            let cellWidth = (collectionViewWidth - 44)/2
            return CGSize(width: cellWidth, height: cellWidth)
        }else{
            let cellWidth = (collectionViewWidth - 44)/2
            return CGSize(width: cellWidth, height: cellWidth)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat{
        if selectionType == .Color{
            return 4
        }else{
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if selectionType == .Color{
            return 7
        }else{
        return 2
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if ((collectionView.contentOffset.y + collectionView.frame.size.height) >= collectionView.contentSize.height)
        {
            if  stockVM.stockData.has_more && !stockVM.isDataLoading && selectionType == .Stock
            {
                stockVM.stokPageNumber = stockVM.stokPageNumber + 1
                getStockData(loader: false)
            }else if backgroundVM.backgrounData.has_more && !backgroundVM.isDataLoading && selectionType == .Background{
                 backgroundVM.backgroundPageNumber = backgroundVM.backgroundPageNumber + 1
                getBackgroundData(loader: false)
            }
        }
    }
}

//MARK: - Private Functions -
private extension LayoutOptionVC {
    func registerCell() {
        collectionView.register(UINib(nibName: "LayoutCell", bundle: Bundle.main), forCellWithReuseIdentifier: "LayoutCell")
        collectionView.register(UINib(nibName: "ColorCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ColorCell")
        collectionView.register(UINib(nibName: "ImageCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ImageCell")
    }
    
    func initialSetup() {
        if selectionType == .Color || selectionType == .Shadow || selectionType == .gradientEndColor || selectionType == .gradientStartColor{
            searchTextField.attributedPlaceholder = NSAttributedString(string: "ENTER_HEX".localized,
        attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
        }else{
            searchTextField.attributedPlaceholder = NSAttributedString(string: "SEARCH".localized,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
        }
        
        gradientView.backgroundColor = UIColor(named: "gray")
    }
    
    func cropImage(image : UIImage, layout : CGSize)  {
        let cropController = CropViewController(croppingStyle: croppingStyle, image: image)
        cropController.delegate = self
        cropController.customAspectRatio = layout //Set the initial aspect ratio as a square
        cropController.aspectRatioLockEnabled = true // The crop box is locked to the aspect ratio and can't be resized away from it
        cropController.resetAspectRatioEnabled = false // When tapping 'reset', the aspect ratio will NOT be reset back to default
        cropController.aspectRatioPickerButtonHidden = true
        
        _APP_DELEGATE.window?.rootViewController?.present(cropController, animated: true, completion: nil)
    }
}
extension LayoutOptionVC : UITextFieldDelegate, EditCategoryVCProtocol{
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        
        
        if !(updatedText.count <= 6) {
            return false
        }
        
        if selectionType == .Color || selectionType == .Shadow || selectionType == .gradientEndColor || selectionType == .gradientStartColor{
            if updatedText.isEmpty{
                colorSet =  masterColorSet
            }else if (updatedText.count < 6){
                colorSet =  masterColorSet.filter({$0.lowercased().contains(updatedText.lowercased())})
            }else{
                if updatedText.checkColorString(){
                    colorSet = [updatedText]
                }else{
                    _APP_ALERT.popAlert(self, message: "INVALID_COLOR_STRING".localized,messageType: .error,alertScreenType: .WithoutNavigation)
                }
            }
            collectionView.reloadData()
        }else if selectionType == .Stock{
            if updatedText.isEmpty  && (updatedText.count < 3)  {
                stockVM.stockIsCategory = true
                stockVM.stokPageNumber = 1
                //            stockVM.stokQueryId = "2"
                getStockData(loader: false)
                
            }else if (updatedText.count >= 3){
                stockVM.stockIsCategory = false
                stockVM.stokPageNumber = 1
                stockVM.searchString = updatedText.lowercased()
                getStockData(loader: false)
            }
        }else if selectionType == .Background{
            if updatedText.isEmpty && (updatedText.count < 3) {
                backgroundVM.backgroundIsCategory = true
                backgroundVM.backgroundPageNumber = 1
                //            stockVM.stokQueryId = "2"
                getBackgroundData(loader: false)
            }else if (updatedText.count >= 3) {
                backgroundVM.backgroundIsCategory = false
                backgroundVM.backgroundPageNumber = 1
                backgroundVM.searchString = updatedText.lowercased()
                getBackgroundData(loader: false)
            }
        }else if selectionType == .Layout{
            if updatedText.isEmpty && (updatedText.count < 3) {
                self.layoutsVM.layouts = self.layoutsVM.layoutsCopy
            }else if (updatedText.count >= 3) {
                self.layoutsVM.layouts = self.layoutsVM.layoutsCopy.filter({($0.key?.lowercased().contains(updatedText.lowercased()) ?? false)})
            }
            collectionView.reloadData()
        }
        
        return true
    }
    
    func getCategoryData(catModel: CategoryModel) {
        if selectionType == .Background{
            backgroundVM.backgroundIsCategory = true
            backgroundVM.backgroundPageNumber = 1
            backgroundVM.backgroundQueryId = catModel
            categorybtn.setTitle(backgroundVM.backgroundQueryId.value, for: .normal)
            getBackgroundData(loader: true)
        }else{
            stockVM.stockIsCategory = true
            stockVM.stokPageNumber = 1
            stockVM.stokQueryId = catModel
            categorybtn.setTitle(stockVM.stokQueryId.value, for: .normal)
            getStockData(loader: true)
        }
    }
}

extension LayoutOptionVC{
    
    func getBackgroundData(loader : Bool) {
       backgroundVM.getHomeAsset (loader: loader, success: { (json) in
            self.collectionView.reloadData()
        })
    }
    
    func getStockData(loader : Bool) {
        stockVM.getHomeAsset (loader: loader, success: { (json) in
            self.collectionView.reloadData()
        })
    }
}

extension LayoutOptionVC: CropViewControllerDelegate {
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        cropViewController.dismiss(animated: true, completion: nil)
        let editVC = self.storyboard?.instantiateViewController(withIdentifier: "EditVC") as! EditVC
            editVC.viewType = .image
            editVC.imageForLayout = image
            editVC.layOutModel = selectedLayoutModel        
        self.navigationController?.pushViewController(editVC, animated: true)
    }
}
