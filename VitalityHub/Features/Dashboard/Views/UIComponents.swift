//
//  UIComponents.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

// MARK: -  Gradient Background
class GradientBackgroundView: UIView {
    
    private let gradientLayer = CAGradientLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        // Deep indigo to dark violet based on 
        let topColor = UIColor(red: 0.16, green: 0.11, blue: 0.35, alpha: 1.0).cgColor
        let bottomColor = UIColor(red: 0.22, green: 0.15, blue: 0.45, alpha: 1.0).cgColor
        
        gradientLayer.colors = [topColor, bottomColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        layer.addSublayer(gradientLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
}

// MARK: - Celestial Header View
class HeaderView: UIView {
    
    let titleLabel = UILabel()
    let dateLabel = UILabel()
    let notificationButton = UIButton(type: .system)
    let badgeLabel = UILabel()
    
    let appIconContainer = UIView()
    let appIcon = UIImageView(image: UIImage(systemName: "waveform.path.ecg"))
    private let iconGradient = CAGradientLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        iconGradient.frame = appIconContainer.bounds
    }
    
    private func setup() {
        // App Icon Container
        appIconContainer.layer.cornerRadius = 20
        appIconContainer.layer.shadowColor = UIColor(red: 0.5, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
        appIconContainer.layer.shadowRadius = 16
        appIconContainer.layer.shadowOpacity = 0.6
        appIconContainer.layer.shadowOffset = CGSize(width: 0, height: 8)
        appIconContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(appIconContainer)
        
        // Gradient for App Icon
        iconGradient.colors = [
            UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0).cgColor as Any,
            UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0).cgColor as Any
        ]
        iconGradient.startPoint = CGPoint(x: 0, y: 0)
        iconGradient.endPoint = CGPoint(x: 1, y: 1)
        iconGradient.cornerRadius = 20
        appIconContainer.layer.addSublayer(iconGradient)
        
        appIcon.tintColor = .white
        appIcon.contentMode = .scaleAspectFit
        appIcon.translatesAutoresizingMaskIntoConstraints = false
        appIconContainer.addSubview(appIcon)
        
        // Title
        titleLabel.text = "VitalityHub"
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Date
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        dateLabel.text = formatter.string(from: Date())
        dateLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        dateLabel.textColor = .white
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dateLabel)
        
        // Notification
        notificationButton.setImage(UIImage(systemName: "bell"), for: .normal)
        notificationButton.tintColor = .white
        notificationButton.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        notificationButton.layer.cornerRadius = 16
        notificationButton.layer.borderWidth = 1
        notificationButton.layer.borderColor = UIColor.white.withAlphaComponent(0.15).cgColor
        notificationButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(notificationButton)
        
        // Badge
        badgeLabel.text = "3"
        badgeLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        badgeLabel.textColor = .white
        badgeLabel.backgroundColor = .systemRed
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 10
        badgeLabel.layer.borderWidth = 1.5
        badgeLabel.layer.borderColor = UIColor.white.cgColor
        badgeLabel.clipsToBounds = true
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(badgeLabel)
        
        NSLayoutConstraint.activate([
            appIconContainer.leadingAnchor.constraint(equalTo: leadingAnchor),
            appIconContainer.centerYAnchor.constraint(equalTo: centerYAnchor),
            appIconContainer.widthAnchor.constraint(equalToConstant: 64),
            appIconContainer.heightAnchor.constraint(equalToConstant: 64),
            
            appIcon.centerXAnchor.constraint(equalTo: appIconContainer.centerXAnchor),
            appIcon.centerYAnchor.constraint(equalTo: appIconContainer.centerYAnchor),
            appIcon.widthAnchor.constraint(equalToConstant: 32),
            appIcon.heightAnchor.constraint(equalToConstant: 32),
            
            titleLabel.leadingAnchor.constraint(equalTo: appIconContainer.trailingAnchor, constant: 16),
            titleLabel.bottomAnchor.constraint(equalTo: centerYAnchor, constant: 0),
            
            dateLabel.leadingAnchor.constraint(equalTo: appIconContainer.trailingAnchor, constant: 16),
            dateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            
            notificationButton.trailingAnchor.constraint(equalTo: trailingAnchor),
            notificationButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            notificationButton.widthAnchor.constraint(equalToConstant: 54),
            notificationButton.heightAnchor.constraint(equalToConstant: 54),
            
            badgeLabel.topAnchor.constraint(equalTo: notificationButton.topAnchor, constant: -6),
            badgeLabel.trailingAnchor.constraint(equalTo: notificationButton.trailingAnchor, constant: 6),
            badgeLabel.widthAnchor.constraint(equalToConstant: 20),
            badgeLabel.heightAnchor.constraint(equalToConstant: 20),
            
            heightAnchor.constraint(equalToConstant: 80)
        ])
    }
}

// MARK: - Floating Tab Bar
class FloatingTabBar: UIView {
    
    let selectionPill = UIView()
    private let gradientLayer = CAGradientLayer()
    var buttons: [UIButton] = []
    private var pillLeadingConstraint: NSLayoutConstraint?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = selectionPill.bounds
    }
    
    private func setup() {
        backgroundColor = UIColor(red: 0.15, green: 0.15, blue: 0.25, alpha: 0.9)
        layer.cornerRadius = 30
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        
        // Selection Pill
        selectionPill.layer.cornerRadius = 22
        selectionPill.clipsToBounds = true
        selectionPill.translatesAutoresizingMaskIntoConstraints = false
        addSubview(selectionPill)
        
        gradientLayer.colors = [
            UIColor(red: 0.35, green: 0.45, blue: 0.70, alpha: 1.0).cgColor as Any,
            UIColor(red: 0.40, green: 0.25, blue: 0.55, alpha: 1.0).cgColor as Any
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        selectionPill.layer.addSublayer(gradientLayer)
        
        let dashboardBtn = createTabButton(title: "Dashboard", icon: "house.fill", isActive: true)
        let scheduleBtn = createTabButton(title: "Schedule", icon: "calendar", isActive: false)
        
        buttons = [dashboardBtn, scheduleBtn]
        
        let stack = UIStackView(arrangedSubviews: buttons)
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            
            selectionPill.topAnchor.constraint(equalTo: stack.topAnchor),
            selectionPill.bottomAnchor.constraint(equalTo: stack.bottomAnchor),
            selectionPill.widthAnchor.constraint(equalTo: stack.widthAnchor, multiplier: 1/2)
        ])
        
        pillLeadingConstraint = selectionPill.leadingAnchor.constraint(equalTo: stack.leadingAnchor)
        pillLeadingConstraint?.isActive = true
    }
    
    func updateSelection(index: Int) {
        for (i, btn) in buttons.enumerated() {
            var config = btn.configuration
            let isActive = i == index
            config?.baseForegroundColor = isActive ? .white : .lightGray
            config?.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = UIFont.systemFont(ofSize: 10, weight: isActive ? .bold : .medium)
                return outgoing
            }
            btn.configuration = config
        }
        
        // Animate Pill
        pillLeadingConstraint?.constant = CGFloat(index) * (bounds.width - 16) / 2
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseInOut, animations: {
            self.layoutIfNeeded()
        }, completion: nil)
    }
    
    private func createTabButton(title: String, icon: String, isActive: Bool) -> UIButton {
        let btn = UIButton(type: .system)
        
        var config = UIButton.Configuration.plain()
        config.title = title
        config.image = UIImage(systemName: icon)
        config.imagePlacement = .top
        config.imagePadding = 4
        config.baseForegroundColor = isActive ? .white : .lightGray
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = UIFont.systemFont(ofSize: 10, weight: isActive ? .bold : .medium)
            return outgoing
        }
        btn.configuration = config
        return btn
    }
}
