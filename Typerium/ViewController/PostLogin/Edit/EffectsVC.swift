//
//  EffectsVC.swift
//  Typerium
//
//  Created by Admin on 12/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
protocol EffectsVCDelegate {
    func getSelectedEffect(image : UIImage, id : String, is_premium: Bool)
}

class EffectsVC: UIViewController {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var gradientView: TPGradientView!
    
    var delegate : EffectsVCDelegate?
    var effectsVM = EffectsVM()
    
      override func viewDidLoad() {
          super.viewDidLoad()
          registerCell()
        getEffects()
        gradientView.backgroundColor = UIColor(named: "gray")
        searchTextField.attributedPlaceholder = NSAttributedString(string: "SEARCH".localized,
        attributes: [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.regularFontOfSize(15)!])
      }
      
      @IBAction func closeAction(sender : UIButton){
          self.dismiss(animated: true, completion: nil)
      }

}

extension EffectsVC : UICollectionViewDelegate, UICollectionViewDataSource{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return effectsVM.effectsData.imagesInfoArr.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row == 0{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TextCell", for: indexPath) as! TextCell
            cell.title.text = "NO_IMAGE".localized
            return cell
        }else{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EffectCell", for: indexPath) as! EffectCell
            let data = self.effectsVM.effectsData.imagesInfoArr[indexPath.row]
            _APP_MANAGER.setImageUsingUrl(avtarImage: cell.effectImage, imageUrl: data.thumbnail_url)
            cell.proView.isHidden = !data.is_premium
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == 0{
            self.dismiss(animated: true, completion: nil)
            self.delegate?.getSelectedEffect(image : UIImage(), id : "-1", is_premium: false)
        }else{
            Utils.showLoader()
            let data = self.effectsVM.effectsData.imagesInfoArr[indexPath.row]
            Utils.getImage(urlString: data.image_url) { (img) in
                if let img = img{
                    self.dismiss(animated: true, completion: nil)
                    self.delegate?.getSelectedEffect(image : img, id : data.id, is_premium: data.is_premium)
                    
                }
            }
        }
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        if ((collectionView.contentOffset.y + collectionView.frame.size.height) >= collectionView.contentSize.height)
        {
            if  self.effectsVM.effectsData.has_more && !effectsVM.isDataLoading
            {
                effectsVM.pageNumber = effectsVM.pageNumber + 1
                effectsVM.isDataLoading = true
                getEffects(loader: false)
            }
        }
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension EffectsVC : UICollectionViewDelegateFlowLayout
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

private extension EffectsVC{
    func registerCell() {
        collectionView.register(UINib(nibName: "EffectCell", bundle: Bundle.main), forCellWithReuseIdentifier: "EffectCell")
        collectionView.register(UINib(nibName: "TextCell", bundle: Bundle.main), forCellWithReuseIdentifier: "TextCell")
        searchTextField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
    }
    
    func getEffects(loader: Bool = true)  {
        effectsVM.getEffectsAsset(loader: loader) { (json) in
            self.collectionView.reloadData()
        }
    }
    
}

extension EffectsVC: UITextFieldDelegate{
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text else { return }
        effectsVM.pageNumber = 1
        effectsVM.searchString = text
        effectsVM.effectsData.imagesInfoArr.removeAll()
        collectionView.reloadData()
        self.getEffects(loader: false)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    
}
