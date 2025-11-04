//
//  TemplateCollectionVC.swift
//  Typerium
//
//  Created by Admin on 08/05/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

protocol TemplateCollectionDelegate {
    func getSelectedTemplate(id : Int)
}


class TemplateCollectionVC: UIViewController {
    @IBOutlet weak var collectionView: UICollectionView!
    
    var delegate : TemplateCollectionDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
    }
    
    @IBAction func closeAction(sender : UIButton){
        self.dismiss(animated: true, completion: nil)
    }
    
}

extension TemplateCollectionVC : UICollectionViewDelegate, UICollectionViewDataSource{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (TemplateEnum.allCases.count - 1)
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TemplateCollectionCell", for: indexPath) as! TemplateCollectionCell
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.dismiss(animated: true, completion: nil)
        delegate?.getSelectedTemplate(id: indexPath.row)
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension TemplateCollectionVC : UICollectionViewDelegateFlowLayout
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

private extension TemplateCollectionVC{
    func registerCell() {
        collectionView.register(UINib(nibName: "TemplateCollectionCell", bundle: Bundle.main), forCellWithReuseIdentifier: "TemplateCollectionCell")
    }
}
