//
//  EditVC.swift
//  Typerium
//
//  Created by Admin on 02/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import CropViewController

enum EditViewType{
    case image
    case plainView
}

enum EditEffectType {
    case Color
    case Shadow
    case Gradient
    case Write
    case Adjustments
    case Templates
    case None
}

enum  EditCategory : Int{
    case Background = 0
    case Text = 1
    case Shapes = 2
    case Effects = 3
}

enum CollectionViewType : Int{
    case EffectsOptionsCollection = 0
    case EditCategoryCollection = 3
    case CategoryOptionCollection = 2
}

extension Notification.Name {
    static let setBackgroundImage = Notification.Name("SetBackgroundImage")
    static let updateTemplateForEdit  = Notification.Name("updateTemplateForEdit")
}

class EditVC: BaseVC {
    private let _undoManager = UndoManager()
    override var undoManager: UndoManager {
      return _undoManager
    }
    
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var CatTitleCollectionView: UICollectionView!
    @IBOutlet weak var effectCollectionView: UICollectionView!
    @IBOutlet weak var editView: UIImageView!
    @IBOutlet weak var undoBtn: UIButton!
    @IBOutlet weak var redoBtn: UIButton!
    @IBOutlet weak var undoRedoView: UIView!
    @IBOutlet weak var editViewWidth: NSLayoutConstraint!
    @IBOutlet weak var editViewHeight: NSLayoutConstraint!
    @IBOutlet weak var optionsViewHeight: NSLayoutConstraint!
    
    var touchLocation: CGPoint?
    var deltaAngle: CGFloat?
    var initialBounds: CGRect?
    var initialDistance: CGFloat?
    var currentScale: Double?
    
    var layOutModel : LayoutInfoViewModel!
    var imageForLayout : UIImage?
    let editData = EditDataViewModel()
    var selectedCategory : EditCategory = .Background
    var viewType : EditViewType = .plainView
    var selectedIndex : Int?
    var selectionType : EditSelectionType = .Layout
    var editEffectType : EditEffectType = .None
    var editVM = EditVM()
    var isBackgroundResume : Bool = false
    var isTemplateEditing: Bool = false
    var selectedColor: String!
    
    //MARK: - Effects variable -
    var aCIImage = CIImage();
    var aCIImageForColorise = CIImage();
    var contrastFilter: CIFilter!;
    var colorCubeFilter : CIFilter!
//    var brightnessFilter: CIFilter!;
//    var saturationFilter: CIFilter!;
    var context = CIContext();
    var layOutSize : CGSize?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        setBackButton()
        initialSetup()
        self.title = layOutModel.displayName
        setNavBarRightButton(image: UIImage(named: "tickBlue"))
//        setLayout()
        if let img = imageForLayout{
            editView.image = imageForLayout
            editVM.isBackgroundSetToColor = false
            editVM.backgroundImage = img
        }
        if selectedColor != nil{
            editVM.backgroundColorOpacity.color = UIColor(hexString: selectedColor)
            editView.backgroundColor = UIColor(hexString: selectedColor)
        }
        
        if editVM.id != nil || isBackgroundResume{
            NotificationCenter.default.addObserver(self, selector: #selector(setBackgroundImage(notification:)), name: .setBackgroundImage, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(updateTemplateForEdit(notification:)), name: .updateTemplateForEdit, object: nil)
        }
        let tapGuesture = UITapGestureRecognizer(target: self, action: #selector(tapOnLayoutView))
        editView.addGestureRecognizer(tapGuesture)
        
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .updateTemplateForEdit, object: nil)
        NotificationCenter.default.removeObserver(self, name: .setBackgroundImage, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        setShadowGradient()
        self.navigationController?.delegate = nil
    }
    

    
    override func rightbarButtonTapped() {
        if !editVM.editTemplateVMArr.isEmpty || !editVM.editShapesArr.isEmpty || editVM.effectsView.image != nil{
            self.editVM.editShapeVM.shapesView.prepareForSelection(false)
            self.removeBoarderFromTemplate(temp: self.editVM.editTextVM.selectedTemplateView)
            let shareVC = self.storyboard?.instantiateViewController(withIdentifier: "EditShareView") as! EditShareView
            shareVC.isColorImage = editVM.isBackgroundSetToColor
            shareVC.editFrameView = editView
            shareVC.layOutInfo = layOutModel
            shareVC.editVM = self.editVM
            shareVC.delegate = self
            self.present(shareVC, animated: true, completion: nil)
        }
    }
    //MARK:- Edit image notification -
    @objc func setBackgroundImage(notification : Notification) {
        if let imageData = notification.object as? [String : UIImage], let img = imageData["image"]{
            self.editVM.backgroundImage = img
            self.editView.image = img
        }
    }
    
    @objc func updateTemplateForEdit(notification : Notification) {
        if (editVM.editTemplateVMArr.count - 1) > editVM.selectedTemplateTag{
            editVM.selectedTemplateTag = editVM.selectedTemplateTag + 1
            editVM.editTextVM = editVM.editTemplateVMArr[editVM.selectedTemplateTag]
            addUpdateTemplateObject(editModel: editVM)
            updateTemplateForUndoRedo(editModel: editVM)
        }else{
            NotificationCenter.default.removeObserver(self, name: .updateTemplateForEdit, object: nil)
        }
    }
    
    //MARK:- Edit Template Structure -
    func renderEditTemplateImage() {
        effectCollectionView.reloadData()
        for (index,temp) in editVM.editTemplateVMArr.enumerated() {
            var tempVM = temp
            var frame = tempVM.selectedTemplateView.frame
            frame = frame.scaleRect(scaleFactor: editVM.scaleFactor)
            tempVM.selectedTemplateView.frame = frame
            tempVM.templateFrame = frame
            editVM.editTemplateArr[index] = tempVM.selectedTemplateView
            editVM.editTemplateVMArr[index] = tempVM
        }
        
        for (index,shape) in editVM.editShapesVMArr.enumerated() {
            var shapeVM = shape
            var frame = shapeVM.shapeFrame!
            frame = frame.scaleRect(scaleFactor: editVM.scaleFactor)
            shapeVM.shapesView.frame = frame
            shapeVM.shapeFrame = frame
            
            let scalev = CGAffineTransform(scaleX: CGFloat(shapeVM.shapeScaleVal), y: CGFloat(shapeVM.shapeScaleVal))
            shapeVM.shapesView.transform = scalev.rotated(by: shapeVM.shapeRotationAngle)
            
            editVM.editShapesArr[index] = shapeVM.shapesView
            editVM.editShapesVMArr[index] = shapeVM
        }
        
        if let tempVm = editVM.editTemplateVMArr.first{
            editVM.selectedTemplateTag = 0
            editVM.editTextVM = tempVm
            addUpdateTemplateObject(editModel: editVM)
            updateTemplateForUndoRedo(editModel: editVM)
        }
        
        for (index,shapeVm) in editVM.editShapesVMArr.enumerated(){
            editVM.selectedShapeTag = index
            editVM.editShapeVM = shapeVm
            addUpdateShapesObject(editModel: editVM)
            updateShapesAssetForUndoAndRedo(editModel: editVM)
        }
        
        setBackgroundForUndoRedo(editModel: editVM)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setLayout()
        if isTemplateEditing || isBackgroundResume {
            renderEditTemplateImage()
            getEffectImage()
            isBackgroundResume = false
            isTemplateEditing = false
        }
    }
    
//    @IBAction func refreshTemplate(sender: UIButton){
//        setUpForSubTemplate()
//    }
    
    @objc func tapOnLayoutView() {
        if !editVM.editTemplateVMArr.isEmpty || !editVM.editShapesArr.isEmpty || editVM.effectsView.image != nil{
            self.editVM.editShapeVM.shapesView.prepareForSelection(false)
            self.removeBoarderFromTemplate(temp: self.editVM.editTextVM.selectedTemplateView)
        }
    }
}

extension EditVC : UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView.tag == CollectionViewType.EffectsOptionsCollection.rawValue {
            return editEffectType == .Templates ? TemplateListEnum.allCases.count : 1
        } else if collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue {
            let rowInfo = editData.editCategory[selectedCategory.rawValue]
            return editData.categoryData[rowInfo[0]]?.count ?? 0
        } else {
            return editData.editCategory.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView.tag == CollectionViewType.EffectsOptionsCollection.rawValue {
            if editEffectType == .Templates {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCollectionCell", for: indexPath) as! TemplateCollectionCell
                cell.cellImage.contentMode = .scaleAspectFit
                if let id = editVM.editTextVM.id, TemplateEnum(rawValue: id)?.rawValue == TemplateListEnum.allCases[indexPath.row].templateEnumValue {
                    cell.cellImage.image = TemplateListEnum.allCases[indexPath.row].tempSelectedImg
                }else{
                    cell.cellImage.image = TemplateListEnum.allCases[indexPath.row].tempImg
                }
                return cell
            }else if editEffectType == .Gradient {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GradientEffectCell", for: indexPath) as! GradientEffectCell
                if selectedCategory == EditCategory.Text{
                    cell.startColorBtn.backgroundColor = editVM.editTextVM.textGradientColor.startColor
                    cell.endColorBtn.backgroundColor = editVM.editTextVM.textGradientColor.endColor
                    cell.slider.value = editVM.editTextVM.textGradientColorDirectionSlider
                } else if selectedCategory == EditCategory.Shapes {
                    cell.startColorBtn.backgroundColor = editVM.editShapeVM.shapesGradientColor.startColor
                    cell.endColorBtn.backgroundColor = editVM.editShapeVM.shapesGradientColor.endColor
                    cell.slider.value = editVM.editShapeVM.shadowGradientColorDirectionSlider
                }
                cell.startColorBtn.addTarget(self, action: #selector(startColor(sender:)), for: .touchUpInside)
                cell.endColorBtn.addTarget(self, action: #selector(endColorColor(sender:)), for: .touchUpInside)
                cell.slider.addTarget(self, action: #selector(gradientSliderValueChanged(sender:)), for: .touchUpInside)
                return cell
            } else if editEffectType == .Shadow {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ShadowEffectCell", for: indexPath) as! ShadowEffectCell
                if selectedCategory == EditCategory.Text{
                    cell.selectedColorView.backgroundColor = editVM.editTextVM.textShadowColorOpacity.color
                    cell.shadowOpecitySlider.value = Float(editVM.editTextVM.textShadowColorOpacity.opacityVal)
                    cell.shadowBlurSlider.value = Float(editVM.editTextVM.textShadowBlur.radiusVal)
                } else if selectedCategory == EditCategory.Shapes {
                    cell.selectedColorView.backgroundColor = editVM.editShapeVM.shapesShadowColorOpacity.color
                    cell.shadowOpecitySlider.value = Float(editVM.editShapeVM.shapesShadowColorOpacity.opacityVal)
                    cell.shadowBlurSlider.value = Float(editVM.editShapeVM.shapesShadowBlur.radiusVal)
                }
                cell.shadowColorBtn.addTarget(self, action: #selector(setShadowColor(sender:)), for: .touchUpInside)
                cell.shadowOpecitySlider.addTarget(self, action: #selector(shadowOpecityAction(slider:)), for: .valueChanged)
                cell.shadowOpecitySlider.isContinuous = false
                cell.shadowBlurSlider.addTarget(self, action: #selector(shadowBlurAction(slider:)), for: .valueChanged)
                cell.shadowBlurSlider.isContinuous = false
                
                return cell
            } else if editEffectType == .Color {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ColorEffectCell", for: indexPath) as! ColorEffectCell
                
                cell.slider.addTarget(self, action: #selector(changeColorOpecityOfItem(slider:)), for: .valueChanged)
                cell.slider.isContinuous = false
                cell.colorBtn.addTarget(self, action: #selector(setColorOnAssets(sender:)), for: .touchUpInside)
                if selectedCategory == EditCategory.Background{
                    cell.selectedColorView.backgroundColor = editVM.backgroundColorOpacity.color
                    cell.slider.value = Float(editVM.backgroundColorOpacity.opacityVal)
                }else if selectedCategory == EditCategory.Text{
                    cell.selectedColorView.backgroundColor = editVM.editTextVM.textColorOpacity.color
                    cell.slider.value = Float(editVM.editTextVM.textColorOpacity.opacityVal)
                }else if selectedCategory == EditCategory.Shapes{
                    cell.selectedColorView.backgroundColor = editVM.editShapeVM.shapesColorOpacity.color
                    cell.slider.value = Float(editVM.editShapeVM.shapesColorOpacity.opacityVal)
                }
                
                return cell
            } else if editEffectType == .Adjustments {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EffectAdjustmentCell", for: indexPath) as! EffectAdjustmentCell
                cell.brightnessSlider.value = editVM.effectAdjustment.bringhtness
                cell.contrastSlider.value = editVM.effectAdjustment.contrast
                cell.saturationSlider.value = editVM.effectAdjustment.saturation
                cell.colouriseSlider.value = CGFloat(editVM.effectAdjustment.colorise)
                cell.brightnessSlider.addTarget(self, action: #selector(sliderBrighnessValueChanged(sender:)), for: .valueChanged)
                cell.brightnessSlider.isContinuous = false
                cell.contrastSlider.addTarget(self, action: #selector(sliderContrastValueChanged(sender:)), for: .valueChanged)
                cell.contrastSlider.isContinuous = false
                cell.saturationSlider.addTarget(self, action: #selector(sliderSaturationValueChanged(sender:)), for: .valueChanged)
                cell.saturationSlider.isContinuous = false
                cell.colouriseSlider.continuous = false
                
                cell.colouriseSlider.actionBlock = {slider,newValue,finished in
                    CATransaction.begin()
                    CATransaction.setValue(true, forKey: kCATransactionDisableActions)
                    self.editVM.isEffectAdjustmentUpdated.colorise = !self.editVM.isEffectAdjustmentUpdated.colorise
                    self.modifyPerson { (editModel) in
                        editModel.effectAdjustment.colorise = Float(newValue)
                    }
                    
//                    cell.colouriseSlider.thumbColor = UIColor(hue: newValue, saturation: 1.0, brightness: 1.0, alpha: 1.0)
                    CATransaction.commit()
                }
                return cell
            } else {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WriteCell", for: indexPath) as! WriteCell
                cell.textField.delegate = self
                cell.textField.text = editVM.editTextVM.fontName
                cell.boldBtn.tintColor = editVM.editTextVM.templateTextAsset.isTextBold ? .white : .gray
                cell.italicBtn.tintColor = editVM.editTextVM.templateTextAsset.isTextItalic ? .white : .gray
                cell.underLineText.tintColor = editVM.editTextVM.templateTextAsset.isTextUnderLine ? .white : .gray
                cell.strikeThroughBtn.tintColor = editVM.editTextVM.templateTextAsset.isStrikeThrough ? .white : .gray
                
                cell.leftAlign.tintColor = editVM.editTextVM.templateTextAlignment.left ? .white : .gray
                cell.centerAlign.tintColor = editVM.editTextVM.templateTextAlignment.center ? .white : .gray
                cell.rightAlign.tintColor = editVM.editTextVM.templateTextAlignment.right ? .white : .gray
                
                
                cell.boldBtn.addTarget(self, action: #selector(setBold(sender:)), for: .touchUpInside)
                cell.italicBtn.addTarget(self, action: #selector(setItalic(sender:)), for: .touchUpInside)
                cell.underLineText.addTarget(self, action: #selector(setUnderLine(sender:)), for: .touchUpInside)
                cell.strikeThroughBtn.addTarget(self, action: #selector(setStrikeLine(sender:)), for: .touchUpInside)
                cell.leftAlign.addTarget(self, action: #selector(setTextLeftAlign(sender:)), for: .touchUpInside)
                cell.centerAlign.addTarget(self, action: #selector(setTextCenterAlign(sender:)), for: .touchUpInside)
                cell.rightAlign.addTarget(self, action: #selector(setTextRightAlign(sender:)), for: .touchUpInside)
                return cell
            }
        } else if collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TextCell", for: indexPath) as! TextCell
            let rowInfo = editData.editCategory[selectedCategory.rawValue]
            cell.title.text = editData.categoryData[rowInfo[0]]?[indexPath.row]
            cell.title.textColor = selectedIndex == indexPath.row ? UIColor(named: "textClr") : UIColor.white.withAlphaComponent(0.5)
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EditCategoryCell", for: indexPath) as! EditCategoryCell
//            cell.gradientImage.isHidden = (editData.editCategory.count - 1) == indexPath.row
            let rowInfo = editData.editCategory[indexPath.row]
            cell.title.text = rowInfo[0]
            cell.catImage.image = UIImage(named: rowInfo[1])
//            cell.blurView.isHidden = true
            cell.contentView.backgroundColor = selectedCategory.rawValue == indexPath.row ? UIColor(named: "darkGray") : .clear
            cell.title.textColor = selectedCategory.rawValue == indexPath.row ? UIColor(named: "textClr") : UIColor.white
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if (selectedCategory == EditCategory.Background)&&(collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue){
            if ( (indexPath.row == 0 || indexPath.row == 1 || indexPath.row == 2)) {
                selectedIndex = indexPath.row
                let type : EditSelectionType =  indexPath.row == 0 ? .Color : indexPath.row  == 1 ? .Background : .Stock
                self.present(self.modalController(selectionType: type, editCategory: .Background), animated: false, completion: nil)
            } else {
                gallaryPickerWithCamera()
            }
            selectedIndex = indexPath.row
            CatTitleCollectionView.reloadData()
            optionsViewHeight.constant = 0
            effectCollectionView.isHidden = true
        } else if (selectedCategory == EditCategory.Text)&&collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue {
            selectedIndex = indexPath.row
            if indexPath.row == 2{
                guard !self.editVM.editTemplateArr.isEmpty else {
                    return
                }
                self.present(self.modalController(selectionType: .Color, editCategory: .Text), animated: false, completion: nil)
                hideShowColorCategoryOption(constant: 0, isHidden: true, color: UIColor())
            }else if indexPath.row == 3{
                guard !self.editVM.editTemplateArr.isEmpty else {
                    return
                }
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Shadow
            }else if indexPath.row == 4{
                guard !self.editVM.editTemplateArr.isEmpty else {
                    return
                }
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Gradient
            }else if indexPath.row == 1{
//                guard !self.editVM.editTemplateArr.isEmpty else {
//                    return
//                }
                optionsViewHeight.constant = 124
                effectCollectionView.isHidden = false
                editEffectType = .Write
                self.getSelectedTemplate(id: TemplateEnum.writeTemplate.rawValue)
            }else{
//                let template = self.storyboard?.instantiateViewController(withIdentifier: "TemplateCollectionVC") as! TemplateCollectionVC
//                self.present(template, animated: true, completion: nil)
//                optionsViewHeight.constant = 0
//                template.delegate = self
//                effectCollectionView.isHidden = true
                
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Templates
            }
            delay(0.01) {
                self.effectCollectionView.reloadData()
            }
            CatTitleCollectionView.reloadData()
        } else if(selectedCategory == EditCategory.Shapes)&&collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue {
            if indexPath.row == 0{
                let shape = self.storyboard?.instantiateViewController(withIdentifier: "ShapesVC") as! ShapesVC
                shape.delegate = self
                self.present(shape, animated: true, completion: nil)
                optionsViewHeight.constant = 0
                effectCollectionView.isHidden = true
            }else if indexPath.row == 1 {
                guard !self.editVM.editShapesArr.isEmpty else {
                    return
                }
                self.present(self.modalController(selectionType: .Color, editCategory: .Shapes), animated: false, completion: nil)
                hideShowColorCategoryOption(constant: 0, isHidden: true, color: UIColor())
            }else if indexPath.row == 2{
                guard !self.editVM.editShapesArr.isEmpty else {
                    return
                }
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Shadow
            }else{
                guard !self.editVM.editShapesArr.isEmpty else {
                    return
                }
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Gradient
            }
            selectedIndex = indexPath.row
            CatTitleCollectionView.reloadData()
            delay(0.01) {
                self.effectCollectionView.reloadData()
            }
        }else if(selectedCategory == EditCategory.Effects)&&collectionView.tag == CollectionViewType.CategoryOptionCollection.rawValue{
            if indexPath.row == 0{
                let template = self.storyboard?.instantiateViewController(withIdentifier: "EffectsVC") as! EffectsVC
                template.delegate = self
                self.present(template, animated: true, completion: nil)
                optionsViewHeight.constant = 0
                effectCollectionView.isHidden = true
            }else if indexPath.row == 1{
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Adjustments
                delay(0.01) {
                    self.effectCollectionView.reloadData()
                }
            }
            selectedIndex = indexPath.row
            CatTitleCollectionView.reloadData()
        }else if collectionView.tag == CollectionViewType.EditCategoryCollection.rawValue{
            selectedIndex = nil
            selectedCategory = EditCategory(rawValue: indexPath.row) ?? .Background
            hideShowColorCategoryOption(constant: 0, isHidden: true)
            
            if selectedCategory == .Shapes{
                let shape = self.storyboard?.instantiateViewController(withIdentifier: "ShapesVC") as! ShapesVC
                shape.delegate = self
                self.present(shape, animated: true, completion: nil)
                optionsViewHeight.constant = 0
                effectCollectionView.isHidden = true
                selectedIndex = 0
            }else if selectedCategory == .Effects{
                let template = self.storyboard?.instantiateViewController(withIdentifier: "EffectsVC") as! EffectsVC
                template.delegate = self
                self.present(template, animated: true, completion: nil)
                optionsViewHeight.constant = 0
                effectCollectionView.isHidden = true
                selectedIndex = 0
            }else if selectedCategory == .Text{
                optionsViewHeight.constant = 84
                effectCollectionView.isHidden = false
                editEffectType = .Templates
                selectedIndex = 0
                delay(0.01) {
                    self.effectCollectionView.reloadData()
                }
            }
            
            CatTitleCollectionView.reloadData()
            categoryCollectionView.reloadData()
        }else if (selectedCategory == EditCategory.Text) && (collectionView.tag == CollectionViewType.EffectsOptionsCollection.rawValue){
            if editEffectType == .Templates{
//                optionsViewHeight.constant = 0
                getSelectedTemplate(id: TemplateListEnum.allCases[indexPath.row].templateEnumValue)
                effectCollectionView.isHidden = false
//                editEffectType = .None
                effectCollectionView.reloadData()
                CatTitleCollectionView.reloadData()
                categoryCollectionView.reloadData()
            }
        }
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension EditVC : UICollectionViewDelegateFlowLayout
{
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if collectionView.tag == 2{
            let flowLayout = collectionViewLayout as! UICollectionViewFlowLayout
            let cellWidth: CGFloat = selectedCategory == EditCategory.Effects ? 73 :  selectedCategory == EditCategory.Background ? 76 : selectedCategory == EditCategory.Shapes ? 62 : 58
            let cellSpacing: CGFloat = flowLayout.minimumInteritemSpacing
            var cellCount = CGFloat(collectionView.numberOfItems(inSection: section))
            var collectionWidth = collectionView.frame.size.width
            var totalWidth: CGFloat
            if #available(iOS 11.0, *) {
                collectionWidth -= collectionView.safeAreaInsets.left + collectionView.safeAreaInsets.right
            }
            repeat {
                totalWidth = cellWidth * cellCount + cellSpacing * (cellCount - 1)
                cellCount -= 1
            } while totalWidth >= collectionWidth
            
            if (totalWidth > 0) {
                let edgeInset = (collectionWidth - totalWidth) / 2
                return UIEdgeInsets.init(top: flowLayout.sectionInset.top, left: edgeInset, bottom: flowLayout.sectionInset.bottom, right: edgeInset)
            } else {
                return flowLayout.sectionInset
            }
        }
            return UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        if collectionView.tag == 0{
            let cellWidth = collectionViewWidth
            if editEffectType == .Templates{
                let collectionViewWidth = collectionView.bounds.size.width
                let cellWidth = (collectionViewWidth - 52)/4
                return CGSize(width: cellWidth, height: cellWidth)
            }else{
                return CGSize(width: cellWidth, height: collectionView.frame.size.height)
            }
        } else if collectionView.tag == 2 {
            let rowInfo = editData.editCategory[selectedCategory.rawValue]
            let catTitleCount : Int = editData.categoryData[rowInfo[0]]?.count ?? 4
            let cellWidth = (collectionViewWidth - 14)/CGFloat(catTitleCount)
            let item = editData.categoryData[rowInfo[0]]?[indexPath.row]
            let itemSize = item?.size(withAttributes: [
                NSAttributedString.Key.font : (UIFont.regularFontOfSize(13) ?? UIFont.boldSystemFont(ofSize: 14))
            ])
            if let itemWidth = itemSize?.width{
                return CGSize(width: (itemWidth), height: 34)
            }
            return CGSize(width: ((itemSize?.width ?? 40 + (cellWidth/2))), height: 34)
        }else{
            let cellWidth = (collectionViewWidth)/4
            return CGSize(width: cellWidth, height: 95)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat{
        if collectionView.tag == 2{
            return selectedCategory == EditCategory.Background ? 29 : 16
        }else{
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if editEffectType == .Templates{
            return 0
        }
        return 2
    }
    
    func hideShowColorCategoryOption(constant : CGFloat , isHidden : Bool, color : UIColor = .white) {
        optionsViewHeight.constant = constant
        effectCollectionView.isHidden = isHidden
        delay(0.01) {
            self.effectCollectionView.reloadData()
        }
        
    }
}

private extension EditVC{
    func registerCell() {
        CatTitleCollectionView.register(UINib(nibName: "TextCell", bundle: Bundle.main), forCellWithReuseIdentifier: "TextCell")
        categoryCollectionView.register(UINib(nibName: "EditCategoryCell", bundle: Bundle.main), forCellWithReuseIdentifier: "EditCategoryCell")
        effectCollectionView.register(UINib(nibName: "ColorEffectCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ColorEffectCell")
        effectCollectionView.register(UINib(nibName: "GradientEffectCell", bundle: Bundle.main), forCellWithReuseIdentifier: "GradientEffectCell")
        effectCollectionView.register(UINib(nibName: "ShadowEffectCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ShadowEffectCell")
        effectCollectionView.register(UINib(nibName: "WriteCell", bundle: Bundle.main), forCellWithReuseIdentifier: "WriteCell")
        effectCollectionView.register(UINib(nibName: "EffectAdjustmentCell", bundle: Bundle.main), forCellWithReuseIdentifier: "EffectAdjustmentCell")
        effectCollectionView.register(UINib(nibName: "TemplateCollectionCell", bundle: Bundle.main), forCellWithReuseIdentifier: "TemplateCollectionCell")
        
    }
    
    func initialSetup()  {
        hideShowColorCategoryOption(constant: 0, isHidden: true)
    }
    
    func setLayout() {
        let usableWidth = UIScreen.main.bounds.size.width - 0//40
        let usableHeight = CatTitleCollectionView.frame.minY - undoRedoView.frame.maxY - 0 // 32
        var finalWidth: CGFloat = 0
        var finalHeight: CGFloat = 0
        var scale: CGFloat = 0
        
        if selectionType == .Layout {
            if let h = layOutModel.layoutInfo.height, let w = layOutModel.layoutInfo.width {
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
        }
        
        self.editVM.scaleFactor = scale
        
        let newSize = CGSize(width: finalWidth, height: finalHeight)
        layOutSize = newSize
        editViewWidth.constant = newSize.width
        editViewHeight.constant = newSize.height
        UIView.animate(withDuration: 0.5) {
            self.view.layoutIfNeeded()
        }
        
    }
    
    @objc func changeColorOpecityOfItem(slider : UISlider) {
        if selectedCategory == EditCategory.Background{
            modifyPerson { (editModel) in
                editModel.backgroundColorOpacity.opacityVal = CGFloat(slider.value)
//                editView.backgroundColor = editModel.backgroundColorOpacity.color.withAlphaComponent(editModel.backgroundColorOpacity.opacityVal)
//                effectCollectionView.reloadData()
            }
        }else if selectedCategory == EditCategory.Text{
            modifyPerson { (editModel) in
                editModel.editTextVM.textColorOpacity.opacityVal = CGFloat(slider.value)
                
                // Update for multiple template
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        }else if selectedCategory == EditCategory.Shapes{
            modifyPerson { (editModel) in
                editModel.editShapeVM.shapesColorOpacity.opacityVal = CGFloat(slider.value)
                editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
            }
            editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
        }
        effectCollectionView.reloadData()
    }
    
    @objc func shadowOpecityAction(slider : UISlider) {
        if selectedCategory == EditCategory.Text{
            guard !self.editVM.editTemplateArr.isEmpty else {
                return
            }
            modifyPerson { (editModel) in
                editModel.editTextVM.textShadowColorOpacity.opacityVal = CGFloat(slider.value)
                
                // Update for multiple template
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        }else if selectedCategory == EditCategory.Shapes{
            guard !self.editVM.editShapesArr.isEmpty else {
                return
            }
            modifyPerson { (editModel) in
                editModel.editShapeVM.shapesShadowColorOpacity.opacityVal = CGFloat(slider.value)
                editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
            }
            editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
        }
        effectCollectionView.reloadData()
    }
    
    @objc func shadowBlurAction(slider : UISlider) {
        if selectedCategory == EditCategory.Text{
            guard !self.editVM.editTemplateArr.isEmpty else {
                return
            }
            modifyPerson { (editModel) in
                editModel.editTextVM.textShadowBlur.radiusVal = CGFloat(slider.value)
                
                // Update for multiple template
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
//            for view in editView.subviews {
//                if view.tag == selectedTemplateTag, let temp = view as? TempletView{
//                    let shadowClr = editVM.editTextVM.textShadowColorOpacity.color.withAlphaComponent(editVM.editTextVM.textShadowColorOpacity.opacityVal)
//                    let textColor = editVM.editTextVM.textColorOpacity.color.withAlphaComponent(editVM.editTextVM.textColorOpacity.opacityVal)
//                    temp.titleLbl.UILableTextShadow(color: textColor, opacity: editVM.editTextVM.textShadowColorOpacity.opacityVal, shadowColor: shadowClr, shadowBlurRadius: editVM.editTextVM.textShadowBlur.radiusVal)
//                }
//            }
        }else if selectedCategory == EditCategory.Shapes{
            guard !self.editVM.editShapesArr.isEmpty else {
                return
            }
            modifyPerson { (editModel) in
                editModel.editShapeVM.shapesShadowBlur.radiusVal = CGFloat(slider.value)
                editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
            }
            editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]

        }
        effectCollectionView.reloadData()
    }
    
    @objc func setShadowColor(sender : UIButton) {
        self.present(self.modalController(selectionType: .Shadow, editCategory: selectedCategory), animated: false, completion: nil)
    }
    @objc func setColorOnAssets(sender : UIButton) {
        self.present(self.modalController(selectionType: .Color, editCategory: selectedCategory), animated: false, completion: nil)
    }
    
    @objc func startColor(sender : UIButton) {
        self.present(self.modalController(selectionType: .gradientStartColor, editCategory: selectedCategory), animated: false, completion: nil)
       }
    
    @objc func endColorColor(sender : UIButton) {
           self.present(self.modalController(selectionType: .gradientEndColor, editCategory: selectedCategory), animated: false, completion: nil)
       }
    
    @objc func gradientSliderValueChanged(sender: UISlider) {
        if selectedCategory == EditCategory.Text{
            modifyPerson { (editModel) in
                editModel.editTextVM.textGradientColorDirectionSlider = sender.value
                
                // Update for multiple template
                editModel.editTemplateVMArr[editModel.selectedTemplateTag] = editModel.editTextVM
            }
        
        }else{
            modifyPerson { (editModel) in
                editModel.editShapeVM.shadowGradientColorDirectionSlider = sender.value
                editModel.editShapesVMArr[editModel.selectedShapeTag] = editModel.editShapeVM
            }
            editVM.editShapeVM = editVM.editShapesVMArr[editVM.selectedShapeTag]
        }
        effectCollectionView.reloadData()
    }
    
    @objc func sliderContrastValueChanged(sender: UISlider) {
        modifyPerson { (editModel) in
            editModel.effectAdjustment.contrast = sender.value
            editModel.isEffectAdjustmentUpdated.contrast = true
            editModel.isEffectAdjustmentUpdated.bringhtness = false
            editModel.isEffectAdjustmentUpdated.saturation = false
        }
        effectCollectionView.reloadData()
    }
    @objc func sliderBrighnessValueChanged(sender: UISlider) {
        modifyPerson { (editModel) in
            editModel.effectAdjustment.bringhtness = sender.value
            editModel.isEffectAdjustmentUpdated.contrast = false
            editModel.isEffectAdjustmentUpdated.bringhtness = true
            editModel.isEffectAdjustmentUpdated.saturation = false
        }

        effectCollectionView.reloadData()
    }
    
    @objc func sliderSaturationValueChanged(sender: UISlider) {
        modifyPerson { (editModel) in
            editModel.effectAdjustment.saturation = sender.value
            editModel.isEffectAdjustmentUpdated.contrast = false
            editModel.isEffectAdjustmentUpdated.bringhtness = false
            editModel.isEffectAdjustmentUpdated.saturation = true
        }

        effectCollectionView.reloadData()
    }
    
}

extension EditVC : UIViewControllerTransitioningDelegate, UINavigationControllerDelegate{
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: false)
    }
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: true)
    }
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: operation == .push)
    }
    
    func modalController(selectionType : EditSelectionType, editCategory : EditCategory) -> UIViewController {
        let selectionVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LayoutSelectionVC") as! LayoutSelectionVC
        selectionVC.selectionType = selectionType
        selectionVC.delegate = self
        selectionVC.modalPresentationStyle = .custom
        selectionVC.transitioningDelegate = self
        selectionVC.editType = editCategory
        selectionVC.layoutSize = self.layOutSize
        return selectionVC
    }
    
    func pushPopAnimatorForPresentation(presenting : Bool) -> UIViewControllerAnimatedTransitioning {
        let animator : PushPopAnimator  = PushPopAnimator()
        animator.isPresenting = presenting;
        return animator;
    }
    
}


//MARK: UIImagePickerControllerDelegate
extension EditVC: UIImagePickerControllerDelegate, CropViewControllerDelegate {
    func gallaryPickerWithCamera() {
        let imagePicker =  UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.navigationBar.titleTextAttributes = [NSAttributedString.Key.foregroundColor:UIColor.black]
        
        let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let photoAction = UIAlertAction(title: "Take_Photo".localized, style: .default, handler: {
            (alert: UIAlertAction) -> Void in
            imagePicker.sourceType = .camera
            self.present(imagePicker, animated: true, completion: nil)
        })
        let libraryAction = UIAlertAction(title: "Choose_from_Library".localized, style: .default, handler: {
            (alert: UIAlertAction) -> Void in
            imagePicker.sourceType = .photoLibrary
            self.present(imagePicker, animated: true, completion: nil)
        })
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        
        optionMenu.addAction(photoAction)
        optionMenu.addAction(libraryAction)
        optionMenu.addAction(cancelAction)
        optionMenu.view.tintColor = .black
        
        self.present(optionMenu, animated: true, completion: nil)
        
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        dismiss(animated: true, completion: nil)
        if let pickedImage = info[.originalImage] as? UIImage, let layout = self.layOutSize {
            
//                editView.image = pickedImage
//                editModel.isBackgroundSetToColor = false
//                editModel.backgroundImage = pickedImage
                cropImage(image: pickedImage, layout: layout)
            
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        cropViewController.dismiss(animated: true, completion: nil)
        modifyPerson { (editModel) in
            editView.image = image
            editModel.isBackgroundSetToColor = false
            editModel.backgroundImage = image
        }
    }
    
    func cropImage(image : UIImage, layout : CGSize)  {
        let cropController = CropViewController(croppingStyle: CropViewCroppingStyle.default, image: image)
        cropController.delegate = self
        cropController.customAspectRatio = layout //Set the initial aspect ratio as a square
        cropController.aspectRatioLockEnabled = true // The crop box is locked to the aspect ratio and can't be resized away from it
        cropController.resetAspectRatioEnabled = false // When tapping 'reset', the aspect ratio will NOT be reset back to default
        cropController.aspectRatioPickerButtonHidden = true
        
        _APP_DELEGATE.window?.rootViewController?.present(cropController, animated: true, completion: nil)
    }
    
}

extension EditVC: UITextFieldDelegate, EditShareViewDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        let template = self.storyboard?.instantiateViewController(withIdentifier: "FontListVC") as! FontListVC
        template.delegate = self
        template.selectedFont = editVM.editTextVM.fontName
        self.present(template, animated: true, completion: nil)
        return false
    }
    
    func closeEditShareView() {
        if editVM.isShapeSelected {
            self.editVM.editShapeVM.shapesView.prepareForSelection(true)
        } else {
            self.addBoarderToTemplate(temp: self.editVM.editTextVM.selectedTemplateView)
        }
        
    }
    
    func getEffectImage() {
        editVM.getImageInfo(imageId: Int(editVM.effectID) ?? 0) {[weak self] (json) in
            guard let `self` = self else{return}
            
            let imageUrl = json["data"]["image_url"].stringValue
            let url = URL(string: imageUrl)
            
            if !imageUrl.isEmpty{
                DispatchQueue.global().async {
                    let data = try? Data(contentsOf: url!) //make sure your image in this url does exist, otherwise unwrap in a if let check / try-catch
                    DispatchQueue.main.async {
                        self.editVM.effectsView = self.createEffects(image: UIImage(data: data!)!)
                        //                    self.editVM.effectsView.image = UIImage(data: data!)
                        self.addUpdateEffectObject(editModel: self.editVM)
                        self.updateContrastOfEffects(editModel: self.editVM)
                        self.updateBrightnessOfEffects(editModel: self.editVM)
                        self.updateSaturationOfEffects(editModel: self.editVM)
                        self.render(editModel: self.editVM)
                    }
                }
            }
        }
    }
}
