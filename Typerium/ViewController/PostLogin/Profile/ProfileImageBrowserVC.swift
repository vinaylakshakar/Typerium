//
//  ProfileImageBrowserVC.swift
//  Typerium
//
//  Created by Admin on 22/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import SDWebImage

protocol ProfileImageBrowserProtocol {
    func openLayoutSelection(creationVM : CreationInfoViewModel)
}

class ProfileImageBrowserVC: UIViewController {
    @IBOutlet weak var browseImage: UIImageView!
    
    var delegate: ProfileImageBrowserProtocol?
    var creationVM: CreationInfoViewModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        browseImage.sd_setImage(with: URL(string: creationVM.imgUrl!)!, completed: nil)
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func editAction(sender : UIButton){
        self.delegate?.openLayoutSelection(creationVM: creationVM)
        self.dismiss(animated: false, completion: nil)
    }
}
