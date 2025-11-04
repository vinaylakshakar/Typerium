//
//  ProfileVC.swift
//  Typerium
//
//  Created by Admin on 22/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SideMenu

class ProfileVC: UIViewController {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var navigationView: UIView!
    @IBOutlet weak var menuBtn: UIButton!
    @IBOutlet weak var createBtn: UIButton!
    @IBOutlet weak var noImageView: UIView!
    @IBOutlet weak var secondCreateBtn: UIButton!
    @IBOutlet weak var noImageViewTopConstraint: NSLayoutConstraint!
    
    var creationsVM: UserCreationsViewModel = UserCreationsViewModel()
    var layoutsVM: LayoutsViewModel = LayoutsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        menuBtn.addTarget(self, action: #selector(leftMenuAction), for: .touchUpInside)
        createBtn.imageEdgeInsets = UIEdgeInsets(top: -20, left: -20, bottom: -28, right: -20)
        secondCreateBtn.imageEdgeInsets = UIEdgeInsets(top: -20, left: -20, bottom: -28, right: -20)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
//        self.navigationController?.delegate = self
        self.collectionView.reloadData()
        self.getCreationsData(loader: false)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.delegate = nil
    }
    
    @IBAction func createAction(_ sender: UIButton) {
        self.navigationController?.delegate = self
        self.navigationController?.pushViewController(self.modalController(type: .Layout), animated: true)
    }
    @IBAction func secondCreateAction(_ sender: UIButton) {
        self.navigationController?.delegate = self
        self.navigationController?.pushViewController(self.modalController(type: .Layout), animated: true)
    }
}

extension ProfileVC : UICollectionViewDelegate, UICollectionViewDataSource{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return section == 0 ? 1 : creationsVM.numberOfItems
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileNavCell", for: indexPath) as! ProfileNavCell
                cell.menuBtn.addTarget(self, action: #selector(leftMenuAction), for: .touchUpInside)
                cell.settingBtn.addTarget(self, action: #selector(openProfileSetting), for: .touchUpInside)
                cell.lblTitle.text = "\(UserInfoViewModel.username)"
                
                let displayName = "\(UserInfoViewModel.firstName) \(UserInfoViewModel.lastName)"
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: displayName)
                attributedString.setColorForText(textForAttribute: displayName, withColor: .white)
                attributedString.setColorForText(textForAttribute: "\(UserInfoViewModel.lastName)", withColor: UIColor(named: "textClr")!)
                cell.lblUsername.attributedText = attributedString
                if UserInfoViewModel.firstName.isEmpty {
                    cell.lblUsername.text = UserInfoViewModel.email
                }
                
                _APP_MANAGER.setProfileImage(imageView: cell.imgProfile)
                cell.descLbl.text = UserInfoViewModel.desc
                return cell
            } else {
                return UICollectionViewCell()
            }
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ProfileImageCell", for: indexPath) as! ProfileImageCell
            let data = creationsVM.itemAtIndex(indexPath.row)
            _APP_MANAGER.setImageUsingUrl(avtarImage: cell.cellImage, imageUrl: data.imgUrl ?? "")
            cell.cellImage.contentMode = .scaleAspectFill
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard indexPath.section != 0 else { return }
        let data = creationsVM.itemAtIndex(indexPath.row)
        
        let broswer = self.storyboard?.instantiateViewController(withIdentifier: "ProfileImageBrowserVC") as! ProfileImageBrowserVC
        broswer.delegate = self
        broswer.creationVM = data
        self.present(broswer, animated: true, completion: nil)
    }
}

//MARK: - CollectionViewDelegateFlowLayout -
extension ProfileVC : UICollectionViewDelegateFlowLayout {
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        if section == 0 {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        } else {
            return UIEdgeInsets(top: 5, left: 20, bottom: 5, right: 20) // margin between cells
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        
        if ((indexPath.section == 0) && (indexPath.row == 0)) {
            let intrinsicMargin: CGFloat = 20 + 20
            let targetWidth: CGFloat = collectionViewWidth - intrinsicMargin
            let labelSize = UILabel.estimatedSize(UserInfoViewModel.desc, targetSize: CGSize(width: targetWidth, height: 0))
            let cellSize = CGSize(width: labelSize.width + intrinsicMargin, height: (labelSize.height + 10))
            noImageViewTopConstraint.constant = (cellSize.height + 192) + 64
            return CGSize(width: collectionViewWidth, height: (cellSize.height + 192))
        } else if ((indexPath.section == 0) && (indexPath.row == 1)) {
            return CGSize(width: collectionViewWidth, height: 54)
        } else {
            let cellWidth = (collectionViewWidth - 40)/2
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

//MARK: - UIScrollViewDelegate -
extension ProfileVC : UIScrollViewDelegate{
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let collectionOffset = collectionView.contentOffset.y
        if collectionOffset > 140 {
            UIView.animate(withDuration: 1.0) {
                self.navigationView.isHidden = false
                self.navigationView.alpha = 1.0
            }
        }else{
            UIView.animate(withDuration: 1.0) {
                self.navigationView.isHidden = true
                self.navigationView.alpha = 0
            }
        }
    }
    
}

private extension ProfileVC{
    func registerCell() {
        collectionView.register(UINib(nibName: "ProfileImageCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ProfileImageCell")
        collectionView.register(UINib(nibName: "ProfileNavCell", bundle: Bundle.main), forCellWithReuseIdentifier: "ProfileNavCell")
    }
    
    @objc func leftMenuAction() {
        if let vc = (SideMenuManager.default.leftMenuNavigationController?.visibleViewController as? MenuVC){
            vc.selectedIndex = 1
            self.present(SideMenuManager.default.leftMenuNavigationController ?? UINavigationController(), animated: true, completion: nil)
        }
    }
    
    @objc func openProfileSetting() {
        let profileSetting = self.storyboard?.instantiateViewController(withIdentifier : "ProfileSettingVC") as! ProfileSettingVC
        self.navigationController?.pushViewController(profileSetting, animated: true)
    }
    
    func getCreationsData(loader : Bool) {
        creationsVM.getCreations { (isSuccess, messageStr) in
            if self.creationsVM.numberOfItems > 0{
                self.noImageView.isHidden = true
                self.createBtn.isHidden = false
            }else{
                self.noImageView.isHidden = false
                self.createBtn.isHidden = true
            }
            self.collectionView.reloadSections(IndexSet(integer: 1))
        }
    }
}

extension ProfileVC : ProfileImageBrowserProtocol{
    func openLayoutSelection(creationVM: CreationInfoViewModel) {
//        self.navigationController?.pushViewController(self.modalController(type: .MyPhotos, image: UIImage(), editInfo: creationVM.editInfo), animated: true)
        
        guard let layoutId = creationVM.layoutId else {
            return
        }
        
        guard let layoutInfoVM = layoutsVM.getLayoutForId(layoutId) else {
            return
        }
        
        let editVC = UIStoryboard(name: "Edit", bundle: nil).instantiateViewController(withIdentifier: "EditVC") as! EditVC
        editVC.layOutModel = layoutInfoVM
        editVC.editVM = editVC.prepareEditVM(editInfoModel: creationVM.editInfo, id: creationVM.id)
        editVC.isTemplateEditing = true
        self.navigationController?.pushViewController(editVC, animated: true)
    }
}

extension ProfileVC : UIViewControllerTransitioningDelegate, UINavigationControllerDelegate{
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: false)
    }
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: true)
    }
    
    func navigationController(_ navigationController: UINavigationController, animationControllerFor operation: UINavigationController.Operation, from fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return self.pushPopAnimatorForPresentation(presenting: operation == .push)
    }
    
    func modalController(type : HomeSideMenuOption, image : UIImage = UIImage(), editInfo : EditInfoModel? = nil) -> UIViewController {
        let selectionVC = UIStoryboard(name: AppStoryboard.Edit.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "LayoutSelectionVC") as! LayoutSelectionVC
        selectionVC.modalPresentationStyle = .custom
        selectionVC.transitioningDelegate = self
        if type == .Layout {
            selectionVC.imageForLayout = nil
        }else{
//            selectionVC.imageForLayout = image
            selectionVC.editInfo = editInfo
            selectionVC.isEditImage = true
        }
        return selectionVC
    }
    
    func pushPopAnimatorForPresentation(presenting : Bool) -> UIViewControllerAnimatedTransitioning {
        let animator : PushPopAnimator  = PushPopAnimator()
        animator.isPresenting = presenting;
        return animator;
    }
    
}
