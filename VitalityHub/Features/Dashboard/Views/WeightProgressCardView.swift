//
//  WeightProgressCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class WeightProgressCardView: UIView {
    
    let titleLabel = UILabel()
    let actionButton = UIButton(type: .system)
    let subtitleLabel = UILabel()
    
    let chartView = UIView()
    private let gradientLayer = CAGradientLayer()
    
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
        titleLabel.text = "Weight Progress"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Action Button
        actionButton.setImage(UIImage(systemName: "scalemass"), for: .normal)
        actionButton.tintColor = .white
        actionButton.backgroundColor = UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0)
        actionButton.layer.cornerRadius = 20
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(actionButton)
        
        // Stat Boxes Stack
        let statsStack = UIStackView()
        statsStack.axis = .horizontal
        statsStack.distribution = .fillEqually
        statsStack.spacing = 12
        statsStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(statsStack)
        
        let currentBox = createStatBox(value: "72.9", label: "CURRENT", color: .systemBlue)
        let lostBox = createStatBox(value: "-2.3", label: "LOST", color: .systemGreen)
        let goalBox = createStatBox(value: "70", label: "GOAL", color: UIColor(red: 0.7, green: 0.3, blue: 1.0, alpha: 1.0))
        
        statsStack.addArrangedSubview(currentBox)
        statsStack.addArrangedSubview(lostBox)
        statsStack.addArrangedSubview(goalBox)
        
        // Progress Bar Container
        let progressContainer = UIView()
        progressContainer.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        progressContainer.layer.cornerRadius = 16
        progressContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressContainer)
        
        let progressTitle = UILabel()
        progressTitle.text = "Progress to goal"
        progressTitle.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        progressTitle.textColor = .lightText
        progressTitle.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(progressTitle)
        
        let progressValue = UILabel()
        progressValue.text = "↘ 44%"
        progressValue.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        progressValue.textColor = .systemGreen
        progressValue.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(progressValue)
        
        let progressBar = UIProgressView(progressViewStyle: .default)
        progressBar.progressTintColor = UIColor(red: 0.7, green: 0.5, blue: 1.0, alpha: 1.0)
        progressBar.trackTintColor = UIColor.white.withAlphaComponent(0.1)
        progressBar.layer.cornerRadius = 4
        progressBar.clipsToBounds = true
        progressBar.progress = 0.44
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(progressBar)
        
        // Chart Container
        let chartContainer = UIView()
        chartContainer.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        chartContainer.layer.cornerRadius = 16
        chartContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(chartContainer)
        
        let chartTitle = UILabel()
        chartTitle.text = "8-week trend"
        chartTitle.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        chartTitle.textColor = .lightText
        chartTitle.translatesAutoresizingMaskIntoConstraints = false
        chartContainer.addSubview(chartTitle)
        
        setupMockChart(in: chartContainer)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            actionButton.topAnchor.constraint(equalTo: topAnchor, constant: 20),
            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            actionButton.widthAnchor.constraint(equalToConstant: 40),
            actionButton.heightAnchor.constraint(equalToConstant: 40),
            
            statsStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            statsStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            statsStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            statsStack.heightAnchor.constraint(equalToConstant: 80),
            
            progressContainer.topAnchor.constraint(equalTo: statsStack.bottomAnchor, constant: 20),
            progressContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            progressContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            progressContainer.heightAnchor.constraint(equalToConstant: 60),
            
            progressTitle.leadingAnchor.constraint(equalTo: progressContainer.leadingAnchor, constant: 16),
            progressTitle.topAnchor.constraint(equalTo: progressContainer.topAnchor, constant: 12),
            
            progressValue.trailingAnchor.constraint(equalTo: progressContainer.trailingAnchor, constant: -16),
            progressValue.centerYAnchor.constraint(equalTo: progressTitle.centerYAnchor),
            
            progressBar.leadingAnchor.constraint(equalTo: progressContainer.leadingAnchor, constant: 16),
            progressBar.trailingAnchor.constraint(equalTo: progressContainer.trailingAnchor, constant: -16),
            progressBar.bottomAnchor.constraint(equalTo: progressContainer.bottomAnchor, constant: -12),
            progressBar.heightAnchor.constraint(equalToConstant: 8),
            
            chartContainer.topAnchor.constraint(equalTo: progressContainer.bottomAnchor, constant: 20),
            chartContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            chartContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            chartContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            chartContainer.heightAnchor.constraint(equalToConstant: 180),
            
            chartTitle.leadingAnchor.constraint(equalTo: chartContainer.leadingAnchor, constant: 16),
            chartTitle.topAnchor.constraint(equalTo: chartContainer.topAnchor, constant: 16)
        ])
    }
    
    private func createStatBox(value: String, label: String, color: UIColor) -> UIView {
        let box = UIView()
        box.backgroundColor = color
        box.layer.cornerRadius = 16
        
        let valLbl = UILabel()
        valLbl.text = value
        valLbl.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        valLbl.textColor = .white
        valLbl.textAlignment = .center
        valLbl.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(valLbl)
        
        let titleLbl = UILabel()
        titleLbl.text = label
        titleLbl.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        titleLbl.textColor = UIColor.white.withAlphaComponent(0.8)
        titleLbl.textAlignment = .center
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(titleLbl)
        
        NSLayoutConstraint.activate([
            valLbl.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            valLbl.centerYAnchor.constraint(equalTo: box.centerYAnchor, constant: -8),
            
            titleLbl.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            titleLbl.topAnchor.constraint(equalTo: valLbl.bottomAnchor, constant: 2)
        ])
        
        return box
    }
    
    private func setupMockChart(in container: UIView) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 40, y: 70))
        path.addLine(to: CGPoint(x: 80, y: 75))
        path.addLine(to: CGPoint(x: 120, y: 80))
        path.addLine(to: CGPoint(x: 160, y: 88))
        path.addLine(to: CGPoint(x: 200, y: 95))
        path.addLine(to: CGPoint(x: 240, y: 100))
        path.addLine(to: CGPoint(x: 280, y: 105))
        path.addLine(to: CGPoint(x: 320, y: 110))
        
        let shapeLayer = CAShapeLayer()
        shapeLayer.path = path.cgPath
        shapeLayer.strokeColor = UIColor(red: 0.6, green: 0.5, blue: 1.0, alpha: 1.0).cgColor
        shapeLayer.lineWidth = 3
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.lineCap = .round
        shapeLayer.lineJoin = .round
        shapeLayer.strokeEnd = 0
        
        container.layer.addSublayer(shapeLayer)
        
        // Animate drawing
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.toValue = 1
        animation.duration = 1.5
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = false
        shapeLayer.add(animation, forKey: "drawChart")
        
        // Add dots
        for (index, x) in stride(from: 40, through: 320, by: 40).enumerated() {
            let dot = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
            dot.backgroundColor = .white
            dot.layer.cornerRadius = 4
            dot.layer.borderWidth = 2
            dot.layer.borderColor = UIColor(red: 0.6, green: 0.5, blue: 1.0, alpha: 1.0).cgColor
            
            // Map roughly to path
            let y = 70 + Double(x - 40) * 0.14
            dot.center = CGPoint(x: Double(x), y: y)
            
            dot.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            dot.alpha = 0
            container.addSubview(dot)
            
            UIView.animate(withDuration: 0.5, delay: 0.2 + Double(index) * 0.1, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
                dot.transform = .identity
                dot.alpha = 1
            }, completion: nil)
        }
    }
}
