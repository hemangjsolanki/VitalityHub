//
//  AnimatedMetricCardCell.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class AnimatedMetricCardCell: UICollectionViewCell {
    
    static let identifier = "AnimatedMetricCardCell"
    
    let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textColor = .label
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.5
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let glassView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .systemThinMaterial)
        let view = UIVisualEffectView(effect: blurEffect)
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let circularProgress = CircularProgressView()
    let liquidWave = LiquidWaveView()
    private var ambientGlowLayer: CAGradientLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.backgroundColor = .clear
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.1
        contentView.layer.shadowOffset = CGSize(width: 0, height: 4)
        contentView.layer.shadowRadius = 8
        
        contentView.addSubview(glassView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(valueLabel)
        
        circularProgress.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(circularProgress)
        
        NSLayoutConstraint.activate([
            glassView.topAnchor.constraint(equalTo: contentView.topAnchor),
            glassView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            glassView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            glassView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: circularProgress.leadingAnchor, constant: -8),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            valueLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            valueLabel.trailingAnchor.constraint(lessThanOrEqualTo: circularProgress.leadingAnchor, constant: -8),
            
            circularProgress.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            circularProgress.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            circularProgress.widthAnchor.constraint(equalToConstant: 60),
            circularProgress.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        liquidWave.translatesAutoresizingMaskIntoConstraints = false
        circularProgress.addSubview(liquidWave)
        NSLayoutConstraint.activate([
            liquidWave.topAnchor.constraint(equalTo: circularProgress.topAnchor),
            liquidWave.bottomAnchor.constraint(equalTo: circularProgress.bottomAnchor),
            liquidWave.leadingAnchor.constraint(equalTo: circularProgress.leadingAnchor),
            liquidWave.trailingAnchor.constraint(equalTo: circularProgress.trailingAnchor)
        ])
        
        setupParallax()
    }
    
    private func setupParallax() {
        let horizontalMotion = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
        horizontalMotion.minimumRelativeValue = -10
        horizontalMotion.maximumRelativeValue = 10
        
        let verticalMotion = UIInterpolatingMotionEffect(keyPath: "center.y", type: .tiltAlongVerticalAxis)
        verticalMotion.minimumRelativeValue = -10
        verticalMotion.maximumRelativeValue = 10
        
        let group = UIMotionEffectGroup()
        group.motionEffects = [horizontalMotion, verticalMotion]
        contentView.addMotionEffect(group)
    }
    
    func configure(title: String, value: String, progress: Float, color: UIColor) {
        titleLabel.text = title
        valueLabel.text = value
        circularProgress.progressColor = color
        
        // Handle Liquid Wave
        if title == "Water" {
            liquidWave.isHidden = false
            liquidWave.waveColor = color
            liquidWave.progress = progress
            // Clear track color to make the bottle mask pop more inside the glassmorphism
            circularProgress.trackColor = .clear
        } else {
            liquidWave.isHidden = true
            liquidWave.stopAnimation()
        }
        
        // Handle Ambient Glow for Sleep
        ambientGlowLayer?.removeFromSuperlayer()
        if title == "Sleep" {
            setupAmbientGlow()
        }
        
        // Add a slight delay for a staggered animation effect when cells load
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.circularProgress.setProgressWithAnimation(duration: 1.0, value: progress)
        }
    }
    
    private func setupAmbientGlow() {
        let glow = CAGradientLayer()
        glow.frame = contentView.bounds
        glow.cornerRadius = 16
        glow.colors = [UIColor.systemIndigo.withAlphaComponent(0.3).cgColor as Any, UIColor.systemPurple.withAlphaComponent(0.0).cgColor as Any]
        glow.startPoint = CGPoint(x: 0, y: 0)
        glow.endPoint = CGPoint(x: 1, y: 1)
        
        // Insert behind glass view
        contentView.layer.insertSublayer(glow, at: 0)
        ambientGlowLayer = glow
        
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 0.3
        animation.toValue = 1.0
        animation.duration = 2.0
        animation.autoreverses = true
        animation.repeatCount = .infinity
        glow.add(animation, forKey: "breathingGlow")
    }
    
    // MARK: - Animations for interactions
    override var isHighlighted: Bool {
        didSet {
            animateBounce(isHighlighted: isHighlighted)
        }
    }
    
    private func animateBounce(isHighlighted: Bool) {
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseOut, .allowUserInteraction], animations: {
            self.transform = isHighlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
            self.contentView.layer.shadowOpacity = isHighlighted ? 0.05 : 0.1
        }, completion: nil)
    }
    
    func flipCard() {
        UIView.transition(with: self.contentView, duration: 0.5, options: .transitionFlipFromRight, animations: {
            // Optional: change color during flip
        }, completion: nil)
    }
}
