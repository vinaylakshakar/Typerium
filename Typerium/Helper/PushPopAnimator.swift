//
//  PushPopAnimator.swift
//  PushTransitions
//
//  Created by Admin on 02/04/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import UIKit

class PushPopAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    
    var isPresenting : Bool = false
    
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.35
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        if let fromVC : UIViewController = transitionContext.viewController(forKey: .from) {
            if let toVC : UIViewController = transitionContext.viewController(forKey: .to) {
                
                let container : UIView = transitionContext.containerView
                let animatingView : UIView =  self.isPresenting ? toVC.view : fromVC.view
                
                let offsetFrame = container.frame.offsetBy(dx: container.frame.width, dy: 0)
                let finalFrame = self.isPresenting ?  container.frame : offsetFrame
                
                if (self.isPresenting) {
                    animatingView.frame = offsetFrame;
                    container.addSubview(animatingView)
                }
                
                UIView.animate(withDuration: self.transitionDuration(using: transitionContext), delay: 0.0, usingSpringWithDamping: 0.9, initialSpringVelocity: 2.0, options: .curveEaseInOut, animations: {
                    animatingView.frame = finalFrame;
                }) { (finished) in
                    let cancelled = transitionContext.transitionWasCancelled
                    transitionContext.completeTransition(!cancelled)
                    
                    if (self.isPresenting && (toVC.navigationController != nil)) {
                        container.insertSubview(fromVC.view, belowSubview: toVC.view)
                        
                    } else if ((fromVC.navigationController != nil) && cancelled) {
                        container.insertSubview(toVC.view, belowSubview: fromVC.view)
                    }
                    
                }
                
            }
        }
    }
}
