//
//  LayoutSelectionVC.swift
//  Typerium
//
//  Created by Admin on 02/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import CropViewController

enum EditSelectionType {
    case Background
    case Stock
    case Color
    case Layout
    case Shadow
    case gradientStartColor
    case gradientEndColor
    
    var titleVal : String{
        switch self {
        case .Background:
            return "BACKGROUNDS_TITLE"
        case .Layout:
            return "SELECT_LAYOUTS"
        case .Stock:
            return "STOCK"
        case .Color,.gradientEndColor, .gradientStartColor, .Shadow:
            return "COLORS"

        }
    }
}

protocol LayoutSelectionVCProtocol {
    func openCategory(editSectionType : EditSelectionType)
    func getSelectedAsset(editSectionType : EditSelectionType, colorHex : String?, image : UIImage?,editCategory : EditCategory)
}

extension LayoutSelectionVCProtocol{
    func openCategory(editSectionType : EditSelectionType){}
    func getSelectedAsset(editSectionType : EditSelectionType, colorHex : String?, image : UIImage?,editCategory : EditCategory){}
}

class LayoutSelectionVC: BaseVC {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var btnHeight: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var categorybtn: UIButton!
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
        titleLabel.text = selectionType.titleVal.localized
        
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
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.delegate = nil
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
        //        self.dismiss(animated: false, completion: nil)
        //        delegate?.openCategory(editSectionType: selectionType)
        let category = self.storyboard?.instantiateViewController(withIdentifier: "EditCategoryVC") as! EditCategoryVC
        category.delegate = self
        category.selectionType = selectionType
        category.selectedCat = selectionType == .Background ? self.backgroundVM.backgroundQueryId : selectionType == .Stock ?  self.stockVM.stokQueryId : CategoryModel(key: "", value: "")
        self.present(category, animated: false, completion: nil)
    }
}

//MARK: - Collection Delegate and Datasource -
extension LayoutSelectionVC : UICollectionViewDelegate, UICollectionViewDataSource{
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
        guard selectionType == .Layout && !(delegate is EditVC) else {
            //            self.dismiss(animated: true, completion: nil)
            if selectionType == .Color || selectionType == .Shadow || selectionType == .gradientEndColor || selectionType == .gradientStartColor{
                closeAction(sender: UIButton())
                self.delegate?.getSelectedAsset(editSectionType: selectionType, colorHex: colorSet[indexPath.row], image: nil, editCategory: editType)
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
                    self.closeAction(sender: UIButton())
                    delay(0.5) {
                        self.cropImage(image: img ?? UIImage(), layout: self.layoutSize)
                    }
                }
            }
            return
        }
        
        
        
        if selectionType == .Layout{
            selectedLayoutModel = layoutsVM.itemAtIndex(index: indexPath.row)
            if let image = imageForLayout, let layout = getLayout(layOutModel: layoutsVM.itemAtIndex(index: indexPath.row)){
                cropImage(image: image, layout: layout)
            }else{
//                let editVC = self.storyboard?.instantiateViewController(withIdentifier: "EditVC") as! EditVC
//                    editVC.viewType = .plainView
//                    editVC.layOutModel = selectedLayoutModel
//                self.navigationController?.pushViewController(editVC, animated: true)
                self.navigationController?.delegate = self
                self.navigationController?.pushViewController(self.modalControllerForLayoutOption(layoutInfoViewModel: selectedLayoutModel, image: nil), animated: true)
                
            }
        }
    }
}
//MARK: - CollectionViewDelegateFlowLayout -
extension LayoutSelectionVC : UICollectionViewDelegateFlowLayout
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
private extension LayoutSelectionVC {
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
        
//        self.gradientView.layer.sublayers = self.gradientView.layer.sublayers?.filter { theLayer in
//                     !theLayer.isKind(of: CAGradientLayer.classForCoder())
//               }
        gradientView.backgroundColor = UIColor(named: "gray")
//        gradientView.setGradientBackground(colorTop: .white, colorBottom: UIColor(named: "textFieldBackClr")!)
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
    
    func getLayout(layOutModel : LayoutInfoViewModel) -> CGSize? {
        if  selectionType == .Layout{
            if let width = layOutModel.layoutInfo.width{
                print("old width \(width)")
                let newWidth = UIScreen.main.bounds.size.width - 40
                let scale = (CGFloat(newWidth)/CGFloat(width))
                if let height = layOutModel.layoutInfo.height{
                    print("old height \(height)")
                    let newHeight = CGFloat(height) * scale
                    print("new height \(newHeight)")
                    let newSize = CGSize(width: newWidth, height: newHeight)
                   return newSize
                }
            }
        }
        return nil
    }
}

extension LayoutSelectionVC : UITextFieldDelegate, EditCategoryVCProtocol{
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


extension LayoutSelectionVC{
    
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

extension LayoutSelectionVC: CropViewControllerDelegate {
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        guard selectionType == .Layout && !(delegate is EditVC) else {
            self.delegate?.getSelectedAsset(editSectionType: selectionType, colorHex: nil, image: image, editCategory: editType)
            cropViewController.dismiss(animated: true, completion: nil)
            return
        }
        cropViewController.dismiss(animated: true, completion: nil)
        let editVC = self.storyboard?.instantiateViewController(withIdentifier: "EditVC") as! EditVC
        if selectionType == .Layout{
            editVC.viewType = .image
            editVC.imageForLayout = image
            editVC.layOutModel = selectedLayoutModel
        }
        if let info = editInfo{
//        editVC.editVM = editVC.prepareEditVM(editInfoModel: info)
        }
        self.navigationController?.pushViewController(editVC, animated: true)
    }
}

extension LayoutSelectionVC : UIViewControllerTransitioningDelegate, UINavigationControllerDelegate{
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: false)
    }
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: true)
    }
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: operation == .push)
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
}
