//
//  WalkthroughVC.swift
//  Typerium
//
//  Created by Admin on 24/03/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit
import AVKit

class WalkthroughVC: BaseVC {
    //MARK:- IBOutlet -
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var getStartedBtn: UIButton!
    @IBOutlet weak var pageController: UIPageControl!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var playerView: UIView!
    
    //MARK: - Varibles-
    private var playerLooper: AVPlayerLooper! // should be defined in class
    private var queuePlayer: AVQueuePlayer!
    var playerLayer: AVPlayerLayer!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        registerCell()
        addPlayer()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    @IBAction func loginAction(_ sender: AnyObject) {
        AppLaunch.presentLogin(vc: self)
    }
    
    @IBAction func getStartedAction(_ sender: AnyObject) {
        let getStarted = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "GetStartedVC")  as! GetStartedVC
        let nvc = UINavigationController(rootViewController: getStarted)
        self.view.window?.rootViewController = nvc
        self.view.window?.makeKeyAndVisible()
    }
    
}

extension WalkthroughVC: UICollectionViewDelegate,UICollectionViewDataSource{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row == 0{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WalkthroughFirstCell", for: indexPath) as! WalkthroughFirstCell
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "WalkthroughCell", for: indexPath) as! WalkthroughCell
            cell.walkImage.image = indexPath.row == 1 ? UIImage(named: "WalkThrough1") : indexPath.row == 2 ? UIImage(named: "WalkThrough2") : UIImage(named: "WalkThrough3")
            cell.walkTitle.text = indexPath.row == 1 ? "WALK1".localized :  indexPath.row == 2 ? "WALK2".localized  : "WALK3".localized
            cell.walkSubTitle.text = indexPath.row == 1 ? "WALK_SUB_1".localized :  indexPath.row == 2 ? "WALK_SUB_2".localized  : "WALK_SUB_3".localized
            cell.walkDesc.text = indexPath.row == 1 ? "WALK1_DESC".localized :  indexPath.row == 2 ? "WALK2_DESC".localized  : "WALK3_DESC".localized
//            cell.getStartedBtn.addTarget(self, action: #selector(getStartedAction(_:)), for: .touchUpInside)
            return cell
        }
    }
    
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        var visibleRect = CGRect()
        visibleRect.origin = collectionView.contentOffset
        visibleRect.size = collectionView.bounds.size
        let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
        guard let indexPath = collectionView.indexPathForItem(at: visiblePoint) else { return }
        pageController.currentPage = indexPath.row
        self.backgroundImage.isHidden = indexPath.row == 0 ? false : true
        self.playerView.isHidden = indexPath.row == 0 ? false : true
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        
    }
    
}

//MARK: - CollectionViewDelegateFlowLayout -
extension WalkthroughVC : UICollectionViewDelegateFlowLayout
{
    //MARK:- COLLECTIONVIEW LAYOUT
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let collectionViewWidth = collectionView.bounds.size.width
        
        return CGSize(width: collectionViewWidth, height: collectionView.bounds.size.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat{
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return  0
    }
}

private extension WalkthroughVC{
    func registerCell() {
        collectionView.register(UINib(nibName: "WalkthroughCell", bundle: Bundle.main), forCellWithReuseIdentifier: "WalkthroughCell")
        collectionView.register(UINib(nibName: "WalkthroughFirstCell", bundle: Bundle.main), forCellWithReuseIdentifier: "WalkthroughFirstCell")
    }
    
    func addPlayer() {
        guard let path = Bundle.main.path(forResource: "Type Vid Loop Cut", ofType:"mp4") else {
            return
        }
        let url = URL(fileURLWithPath: path)
        let asset: AVAsset = AVAsset(url: url)
        let playerItem = AVPlayerItem(asset: asset)
        self.queuePlayer = AVQueuePlayer(playerItem: playerItem)
        // Create a new player looper with the queue player and template item
        self.playerLooper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem)
        playerLayer = AVPlayerLayer(player: queuePlayer)
//        playerLayer.player = queuePlayer
        playerLayer.frame = self.playerView.bounds
        playerLayer.videoGravity = AVLayerVideoGravity.resize
        self.playerView.layer.addSublayer(playerLayer)
        playerLayer.player?.play()
        
        
//        let playerItem = AVPlayerItem(url: url)
//        player = AVPlayer(playerItem: playerItem)
//        let playerLayer = AVPlayerLayer(player: player)
//        playerLayer.frame = self.playerView.bounds
//        print("...........\(self.playerView.bounds)")
//        playerLayer.videoGravity = AVLayerVideoGravity.resize
//        self.playerView.layer.addSublayer(playerLayer)
//        player.play()
//    }
    }
}
