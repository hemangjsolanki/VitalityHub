//
//  CircularProgressView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class CircularProgressView: UIView {

    private var progressLayer = CAShapeLayer()
    private var trackLayer = CAShapeLayer()
    private var gradientLayer = CAGradientLayer()
    
    var progressColor: UIColor = .systemBlue {
        didSet {
            updateColors()
        }
    }
    
    var gradientColors: [UIColor]? {
        didSet {
            updateColors()
        }
    }
    
    private func updateColors() {
        if let colors = gradientColors {
            gradientLayer.colors = colors.map { $0.cgColor as Any }
        } else {
            gradientLayer.colors = [progressColor.cgColor as Any, progressColor.cgColor as Any]
        }
    }
    
    var trackColor: UIColor = .systemGray5 {
        didSet {
            trackLayer.strokeColor = trackColor.cgColor
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }
    
    private func setupLayers() {
        self.backgroundColor = .clear
        
        let radius = max(0, (frame.size.width - 10) / 2.0)
        let circularPath = UIBezierPath(arcCenter: CGPoint(x: frame.size.width / 2.0, y: frame.size.height / 2.0), radius: radius, startAngle: -.pi / 2, endAngle: 3 * .pi / 2, clockwise: true)
        
        trackLayer.path = circularPath.cgPath
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = trackColor.cgColor
        trackLayer.lineWidth = 8.0
        trackLayer.strokeEnd = 1.0
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)
        
        progressLayer.path = circularPath.cgPath
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.white.cgColor // Mask needs opaque color
        progressLayer.lineWidth = 8.0
        progressLayer.strokeEnd = 0.0
        progressLayer.lineCap = .round
        
        gradientLayer.startPoint = CGPoint(x: 1, y: 0) // Top Right
        gradientLayer.endPoint = CGPoint(x: 0, y: 1) // Bottom Left
        gradientLayer.mask = progressLayer
        
        updateColors()
        
        layer.addSublayer(gradientLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = max(0, (bounds.width - 10) / 2.0)
        let circularPath = UIBezierPath(arcCenter: CGPoint(x: bounds.midX, y: bounds.midY), radius: radius, startAngle: -.pi / 2, endAngle: 3 * .pi / 2, clockwise: true)
        trackLayer.path = circularPath.cgPath
        progressLayer.path = circularPath.cgPath
        gradientLayer.frame = bounds
    }
    
    func setProgressWithAnimation(duration: TimeInterval, value: Float) {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.duration = duration
        animation.fromValue = progressLayer.strokeEnd
        animation.toValue = value
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        progressLayer.strokeEnd = CGFloat(value)
        progressLayer.add(animation, forKey: "animateprogress")
        
        if value >= 1.0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                self.pulse()
            }
        }
    }
    
    private func pulse() {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.2
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.1
        pulseAnimation.autoreverses = true
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(pulseAnimation, forKey: "pulse")
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
