//
//  WaterIntakeCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class WaterIntakeCardView: UIView {
    
    private let titleLabel = UILabel()
    private let topIconContainer = UIView()
    private let topIcon = UIImageView(image: UIImage(systemName: "drop"))
    
    private let circularProgress = CircularProgressView()
    private let centerDropIcon = UIImageView(image: UIImage(systemName: "drop.fill"))
    private let progressLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    private let dropsStackView = UIStackView()
    private var dropImageViews: [UIImageView] = []
    
    // Bottom Buttons
    private let minusButton = UIButton(type: .system)
    let actionButton = GradientButton() // This will be the "+ Add Glass" button
    
    var onWaterChanged: (() -> Void)?
    
    private let gradientLayer = CAGradientLayer()
    
    private var currentGlasses: Int = 0
    private var totalGlasses: Int = 8
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
    
    private func setup() {
        // Deep purple gradient background
        gradientLayer.colors = [
            UIColor(red: 0.35, green: 0.28, blue: 0.60, alpha: 1.0).cgColor as Any,
            UIColor(red: 0.22, green: 0.17, blue: 0.40, alpha: 1.0).cgColor as Any
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.cornerRadius = 24
        layer.insertSublayer(gradientLayer, at: 0)
        
        layer.cornerRadius = 24
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.05).cgColor
        
        // Title
        titleLabel.text = "Water Intake"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Top Right Icon
        topIconContainer.backgroundColor = UIColor(red: 0.0, green: 0.7, blue: 1.0, alpha: 1.0)
        topIconContainer.layer.cornerRadius = 16
        topIconContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(topIconContainer)
        
        topIcon.tintColor = .white
        topIcon.translatesAutoresizingMaskIntoConstraints = false
        topIconContainer.addSubview(topIcon)
        
        // Progress Ring
        circularProgress.trackColor = UIColor.white.withAlphaComponent(0.05)
        circularProgress.gradientColors = [
            UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0),
            UIColor(red: 0.0, green: 0.4, blue: 1.0, alpha: 1.0)
        ]
        circularProgress.translatesAutoresizingMaskIntoConstraints = false
        addSubview(circularProgress)
        
        // Text inside ring
        centerDropIcon.tintColor = UIColor(red: 0.0, green: 0.7, blue: 1.0, alpha: 1.0)
        centerDropIcon.translatesAutoresizingMaskIntoConstraints = false
        addSubview(centerDropIcon)
        
        progressLabel.text = "0"
        progressLabel.font = UIFont.systemFont(ofSize: 36, weight: .bold)
        progressLabel.textColor = .white
        progressLabel.textAlignment = .center
        progressLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressLabel)
        
        subtitleLabel.text = "of 8 glasses"
        subtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(subtitleLabel)
        
        // Drops grid (2 rows of 4)
        dropsStackView.axis = .vertical
        dropsStackView.spacing = 20
        dropsStackView.distribution = .fillEqually
        dropsStackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(dropsStackView)
        
        // Minus Button
        minusButton.setTitle("—", for: .normal)
        minusButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        minusButton.setTitleColor(UIColor.white.withAlphaComponent(0.7), for: .normal)
        minusButton.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        minusButton.layer.cornerRadius = 16
        minusButton.layer.borderWidth = 1
        minusButton.layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        minusButton.translatesAutoresizingMaskIntoConstraints = false
        minusButton.addTarget(self, action: #selector(minusTapped), for: .touchUpInside)
        addSubview(minusButton)
        
        // Add Glass Button
        actionButton.setTitle("+ Add Glass", for: .normal)
        actionButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.layer.cornerRadius = 16
        actionButton.layer.shadowColor = UIColor(red: 0.0, green: 0.5, blue: 1.0, alpha: 1.0).cgColor
        actionButton.layer.shadowRadius = 15
        actionButton.layer.shadowOpacity = 0.5
        actionButton.layer.shadowOffset = CGSize(width: 0, height: 8)
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(actionButton)
        
        // Note: the actionButton handles adding via DashboardViewController (or we can handle it directly here if we want real-time CoreData without VC).
        // Let's handle it directly to be self-contained for real-life experience.
        actionButton.addTarget(self, action: #selector(addTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 32),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            topIconContainer.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            topIconContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            topIconContainer.widthAnchor.constraint(equalToConstant: 44),
            topIconContainer.heightAnchor.constraint(equalToConstant: 44),
            
            topIcon.centerXAnchor.constraint(equalTo: topIconContainer.centerXAnchor),
            topIcon.centerYAnchor.constraint(equalTo: topIconContainer.centerYAnchor),
            topIcon.widthAnchor.constraint(equalToConstant: 16),
            topIcon.heightAnchor.constraint(equalToConstant: 20),
            
            circularProgress.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            circularProgress.centerXAnchor.constraint(equalTo: centerXAnchor),
            circularProgress.widthAnchor.constraint(equalToConstant: 150),
            circularProgress.heightAnchor.constraint(equalToConstant: 150),
            
            progressLabel.centerYAnchor.constraint(equalTo: circularProgress.centerYAnchor),
            progressLabel.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            
            centerDropIcon.bottomAnchor.constraint(equalTo: progressLabel.topAnchor, constant: -4),
            centerDropIcon.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            centerDropIcon.widthAnchor.constraint(equalToConstant: 16),
            centerDropIcon.heightAnchor.constraint(equalToConstant: 20),
            
            subtitleLabel.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 4),
            subtitleLabel.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            
            dropsStackView.topAnchor.constraint(equalTo: circularProgress.bottomAnchor, constant: 40),
            dropsStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 40),
            dropsStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -40),
            
            minusButton.topAnchor.constraint(equalTo: dropsStackView.bottomAnchor, constant: 40),
            minusButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            minusButton.widthAnchor.constraint(equalToConstant: 100),
            minusButton.heightAnchor.constraint(equalToConstant: 54),
            minusButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            
            actionButton.topAnchor.constraint(equalTo: minusButton.topAnchor),
            actionButton.leadingAnchor.constraint(equalTo: minusButton.trailingAnchor, constant: 16),
            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            actionButton.heightAnchor.constraint(equalToConstant: 54)
        ])
        
        setupDropViews(total: totalGlasses)
        loadData()
    }
    
    private func loadData() {
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        let req: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        req.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        
        var totalOz: Double = 0
        if let logs = try? context.fetch(req) {
            totalOz = logs.reduce(0) { $0 + $1.amountInOunces }
        }
        
        let glasses = Int(round(totalOz / 375.0)) // 1 glass = 375ml
        self.currentGlasses = glasses
        configure(glasses: glasses, total: 8)
    }
    
    @objc private func addTapped() {
        // Save to CoreData
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let log = WaterLog(context: context)
        log.id = UUID()
        log.amountInOunces = 375.0 // 1 glass in ml
        log.date = today
        
        CoreDataManager.shared.saveContext()
        
        loadData()
        onWaterChanged?()
        
        // Button bounce
        actionButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
            self.actionButton.transform = .identity
        })
    }
    
    @objc private func minusTapped() {
        guard currentGlasses > 0 else { return }
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let req: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        req.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        req.fetchLimit = 1
        
        if let lastLog = try? context.fetch(req).first {
            context.delete(lastLog)
            CoreDataManager.shared.saveContext()
            loadData()
            onWaterChanged?()
        }
        
        // Button bounce
        minusButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
            self.minusButton.transform = .identity
        })
    }
    
    private func setupDropViews(total: Int) {
        dropsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        dropImageViews.removeAll()
        
        let row1 = UIStackView()
        row1.axis = .horizontal
        row1.distribution = .equalSpacing
        
        let row2 = UIStackView()
        row2.axis = .horizontal
        row2.distribution = .equalSpacing
        
        for i in 0..<total {
            let iv = UIImageView()
            iv.image = UIImage(systemName: "drop")
            iv.tintColor = UIColor.white.withAlphaComponent(0.2)
            iv.contentMode = .scaleAspectFit
            iv.widthAnchor.constraint(equalToConstant: 24).isActive = true
            iv.heightAnchor.constraint(equalToConstant: 28).isActive = true
            
            dropImageViews.append(iv)
            
            if i < 4 {
                row1.addArrangedSubview(iv)
            } else {
                row2.addArrangedSubview(iv)
            }
        }
        
        dropsStackView.addArrangedSubview(row1)
        dropsStackView.addArrangedSubview(row2)
    }
    
    func updateDrops(filled: Int, total: Int) {
        // In case total changed (which doesn't happen right now, but just in case)
        if dropImageViews.count != total {
            setupDropViews(total: total)
        }
        
        for (index, iv) in dropImageViews.enumerated() {
            let isFilled = index < filled
            let wasFilled = iv.tintColor == UIColor(red: 0.0, green: 0.7, blue: 1.0, alpha: 1.0)
            
            if isFilled {
                iv.image = UIImage(systemName: "drop.fill")
                iv.tintColor = UIColor(red: 0.0, green: 0.7, blue: 1.0, alpha: 1.0)
                iv.layer.shadowColor = UIColor(red: 0.0, green: 0.7, blue: 1.0, alpha: 1.0).cgColor
                iv.layer.shadowRadius = 8
                iv.layer.shadowOpacity = 0.8
                iv.layer.shadowOffset = .zero
                
                if !wasFilled {
                    // Pop animation for NEWLY filled drop only
                    iv.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
                    iv.alpha = 0
                    UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
                        iv.transform = .identity
                        iv.alpha = 1
                    }, completion: { _ in
                        self.addFloatingAnimation(to: iv, index: index)
                    })
                } else if iv.layer.animation(forKey: "floating") == nil {
                    // Ensure existing filled drops are floating
                    self.addFloatingAnimation(to: iv, index: index)
                }
            } else {
                iv.image = UIImage(systemName: "drop")
                iv.tintColor = UIColor.white.withAlphaComponent(0.2)
                iv.layer.shadowOpacity = 0
                iv.layer.removeAnimation(forKey: "floating")
                iv.transform = .identity
                iv.alpha = 1
            }
        }
    }
    
    private func addFloatingAnimation(to view: UIView, index: Int) {
        if view.layer.animation(forKey: "floating") != nil { return }
        
        let animation = CABasicAnimation(keyPath: "transform.translation.y")
        animation.duration = 2.0
        animation.fromValue = 0
        animation.toValue = -6 // Float up by 6pt
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.timeOffset = Double(index) * 0.4
        
        view.layer.add(animation, forKey: "floating")
    }
    
    func configure(glasses: Int, total: Int) {
        self.currentGlasses = glasses
        self.totalGlasses = total
        
        progressLabel.text = "\(glasses)"
        subtitleLabel.text = "of \(total) glasses"
        
        let targetProgress = Float(glasses) / Float(total)
        circularProgress.setProgressWithAnimation(duration: 0.8, value: targetProgress)
        
        updateDrops(filled: glasses, total: total)
    }
}

// MARK: - Gradient Button
class GradientButton: UIButton {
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
        gradientLayer.colors = [
            UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0).cgColor as Any,
            UIColor(red: 0.0, green: 0.4, blue: 1.0, alpha: 1.0).cgColor as Any
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.insertSublayer(gradientLayer, at: 0)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        gradientLayer.cornerRadius = layer.cornerRadius
    }
}
