//
//  ShapesVC.swift
//  Typerium
//
//  Created by Admin on 11/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol ShapesVCDelegate{
    func getSelectedShapes(img: UIImage,is_premium: Bool, imageId: Int)
}

class ShapesVC: UIViewController {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var gradientView: TPGradientView!
    
    var delegate : ShapesVCDelegate?
    var shapesVM = ShapesVM()
    
      override func viewDidLoad() {
          super.viewDidLoad()
          registerCell()
        gradientView.backgroundColor = UIColor(named: "gray")
        searchTextField.attributedPlaceholder = NSAttributedString(string: "SEARCH".localized,
        attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
        getShapes()
      }
      
      @IBAction func closeAction(sender : UIButton){
          self.dismiss(animated: true, completion: nil)
      }

}

extension ShapesVC : UICollectionViewDelegate, UICollectionViewDataSource{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.shapesVM.shapesData.imagesInfoArr.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCollectionCell", for: indexPath) as! TemplateCollectionCell
//        cell.cellImage.image = UIImage(named: "star")
        cell.cellImage.contentMode = .scaleAspectFit
        let data = self.shapesVM.shapesData.imagesInfoArr[indexPath.row]
        cell.proView.isHidden = !data.is_premium
        _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.thumbnail_url)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let data = self.shapesVM.shapesData.imagesInfoArr[indexPath.row]
        Utils.showLoader()
        Utils.getImage(urlString: data.image_url) { (img) in
            if let img = img{
                self.dismiss(animated: true, completion: nil)
                self.delegate?.getSelectedShapes(img: img, is_premium: data.is_premium, imageId: Int(data.id) ?? 0)
            }
        }        
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if ((collectionView.contentOffset.y + collectionView.frame.size.height) >= collectionView.contentSize.height)
        {
            if  self.shapesVM.shapesData.has_more && !shapesVM.isDataLoading
            {
                shapesVM.pageNumber = shapesVM.pageNumber + 1
                shapesVM.isDataLoading = true
                getShapes(loader: false)
            }
        }
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension ShapesVC : UICollectionViewDelegateFlowLayout
{
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        
        return UIEdgeInsets(top: 5, left: 20, bottom: 5, right: 20) // margin between cells
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        let cellWidth = (collectionViewWidth - 52)/2
        return CGSize(width: cellWidth, height: cellWidth)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat{
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12.0
    }
}

private extension ShapesVC{
    func registerCell() {
        collectionView.register(UINib(nibName: "TemplateCollectionCell", bundle: Bundle.main), forCellWithReuseIdentifier: "TemplateCollectionCell")
        searchTextField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
    }
    
    func getShapes(loader: Bool = true)  {
        shapesVM.getEffectsAsset(loader: loader) { (json) in
            self.collectionView.reloadData()
        }
    }
}

extension ShapesVC: UITextFieldDelegate{
    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        shapesVM.pageNumber = 1
        shapesVM.searchString = text
        shapesVM.shapesData.imagesInfoArr.removeAll()
        collectionView.reloadData()
        self.getShapes(loader: false)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
}
