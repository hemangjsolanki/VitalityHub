//
//  MainTabBarController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class MainTabBarController: UITabBarController, UITabBarControllerDelegate {
    
    private let customTabBar = FloatingTabBar()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.delegate = self
        
        let dashboardVC = DashboardViewController()
        let scheduleVC = ScheduleViewController()
        
        viewControllers = [dashboardVC, scheduleVC]
        
        tabBar.isHidden = true
        
        setupCustomTabBar()
    }
    
    private func setupCustomTabBar() {
        customTabBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customTabBar)
        
        NSLayoutConstraint.activate([
            customTabBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -10),
            customTabBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            customTabBar.widthAnchor.constraint(equalToConstant: 280),
            customTabBar.heightAnchor.constraint(equalToConstant: 70)
        ])
        
        // Link buttons
        let stack = customTabBar.subviews.compactMap { $0 as? UIStackView }.first
        if let buttons = stack?.arrangedSubviews as? [UIButton], buttons.count >= 2 {
            buttons[0].addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            buttons[1].addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
            
            buttons[0].tag = 0
            buttons[1].tag = 1
        }
    }
    
    @objc private func tabTapped(_ sender: UIButton) {
        selectedIndex = sender.tag
        customTabBar.updateSelection(index: sender.tag)
        
        if sender.tag == 0 {
            if let dashVC = viewControllers?[0] as? DashboardViewController {
                dashVC.scrollToTop()
            }
        }
    }
    
    func tabBarController(_ tabBarController: UITabBarController, animationControllerForTransitionFrom fromVC: UIViewController, to toVC: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return TabBarAnimator()
    }
}

class TabBarAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    func transitionDuration(using transitionContext: UIViewControllerContextTransitioning?) -> TimeInterval {
        return 0.4
    }
    
    func animateTransition(using transitionContext: UIViewControllerContextTransitioning) {
        guard let fromVC = transitionContext.viewController(forKey: .from),
              let toVC = transitionContext.viewController(forKey: .to),
              let fromView = fromVC.view,
              let toView = toVC.view else {
            transitionContext.completeTransition(false)
            return
        }
        
        let container = transitionContext.containerView
        
        // Find indexes
        guard let tabController = fromVC.tabBarController,
              let viewControllers = tabController.viewControllers,
              let fromIndex = viewControllers.firstIndex(of: fromVC),
              let toIndex = viewControllers.firstIndex(of: toVC) else {
            transitionContext.completeTransition(false)
            return
        }
        
        let isMovingRight = toIndex > fromIndex
        let offset = container.bounds.width * 0.15
        
        container.addSubview(toView)
        toView.frame = transitionContext.finalFrame(for: toVC)
        toView.transform = CGAffineTransform(translationX: isMovingRight ? offset : -offset, y: 0)
        toView.alpha = 0
        
        UIView.animate(withDuration: transitionDuration(using: transitionContext),
                       delay: 0,
                       usingSpringWithDamping: 0.9,
                       initialSpringVelocity: 0.2,
                       options: .curveEaseInOut,
                       animations: {
            fromView.transform = CGAffineTransform(translationX: isMovingRight ? -offset : offset, y: 0)
            fromView.alpha = 0
            
            toView.transform = .identity
            toView.alpha = 1
        }) { finished in
            fromView.transform = .identity
            fromView.alpha = 1
            transitionContext.completeTransition(finished && !transitionContext.transitionWasCancelled)
        }
    }
}
