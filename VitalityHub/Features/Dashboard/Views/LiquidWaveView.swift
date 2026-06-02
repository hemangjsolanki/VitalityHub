//
//  LiquidWaveView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class LiquidWaveView: UIView {
    
    private let waveLayer = CAShapeLayer()
    private var displayLink: CADisplayLink?
    private var phase: CGFloat = 0.0
    
    var progress: Float = 0.0 {
        didSet {
            // Cap progress between 0.0 and 1.0
            self.progress = min(max(progress, 0.0), 1.0)
            updateWave()
        }
    }
    
    var waveColor: UIColor = .systemBlue {
        didSet {
            waveLayer.fillColor = waveColor.withAlphaComponent(0.6).cgColor
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        backgroundColor = .clear
        clipsToBounds = true
        
        waveLayer.fillColor = waveColor.withAlphaComponent(0.6).cgColor
        layer.addSublayer(waveLayer)
        
        startAnimation()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        applyBottleMask()
        updateWave()
    }
    
    private func applyBottleMask() {
        let path = UIBezierPath()
        let w = bounds.width
        let h = bounds.height
        
        guard w > 0 && h > 0 else { return }
        
        // Simple bottle shape
        let neckWidth = w * 0.4
        let neckHeight = h * 0.2
        let bodyRadius = w * 0.1
        
        // Start at top left of neck
        path.move(to: CGPoint(x: (w - neckWidth)/2, y: 0))
        path.addLine(to: CGPoint(x: (w + neckWidth)/2, y: 0))
        path.addLine(to: CGPoint(x: (w + neckWidth)/2, y: neckHeight))
        
        // Right shoulder
        path.addArc(withCenter: CGPoint(x: w - bodyRadius, y: neckHeight + bodyRadius), radius: bodyRadius, startAngle: -.pi/2, endAngle: 0, clockwise: true)
        
        // Right body
        path.addLine(to: CGPoint(x: w, y: h - bodyRadius))
        
        // Bottom right corner
        path.addArc(withCenter: CGPoint(x: w - bodyRadius, y: h - bodyRadius), radius: bodyRadius, startAngle: 0, endAngle: .pi/2, clockwise: true)
        
        // Bottom edge
        path.addLine(to: CGPoint(x: bodyRadius, y: h))
        
        // Bottom left corner
        path.addArc(withCenter: CGPoint(x: bodyRadius, y: h - bodyRadius), radius: bodyRadius, startAngle: .pi/2, endAngle: .pi, clockwise: true)
        
        // Left body
        path.addLine(to: CGPoint(x: 0, y: neckHeight + bodyRadius))
        
        // Left shoulder
        path.addArc(withCenter: CGPoint(x: bodyRadius, y: neckHeight + bodyRadius), radius: bodyRadius, startAngle: .pi, endAngle: 3 * .pi / 2, clockwise: true)
        
        // Back to neck
        path.addLine(to: CGPoint(x: (w - neckWidth)/2, y: neckHeight))
        path.close()
        
        let mask = CAShapeLayer()
        mask.path = path.cgPath
        layer.mask = mask
    }
    
    private func startAnimation() {
        displayLink = CADisplayLink(target: self, selector: #selector(updateWave))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
    }
    
    @objc private func updateWave() {
        phase -= 0.05 // Speed of the wave
        
        let path = UIBezierPath()
        let width = bounds.width
        let height = bounds.height
        
        guard width > 0 && height > 0 else { return }
        
        // Calculate the base Y position based on progress (0.0 progress = bottom, 1.0 = top)
        let baseY = height * CGFloat(1.0 - progress)
        
        // Amplitude (height of wave) gets smaller as it gets full or empty
        let amplitude: CGFloat = (progress > 0.0 && progress < 1.0) ? 5.0 : 0.0
        
        path.move(to: CGPoint(x: 0, y: baseY))
        
        for x in stride(from: 0, through: width, by: 2) {
            let relativeX = x / width
            // Sine wave formula: y = A * sin(2π(x / λ) + φ) + offset
            // λ (wavelength) is 1.0 so it completes one wave across the width
            let y = amplitude * sin(2 * .pi * relativeX + phase) + baseY
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.close()
        
        waveLayer.path = path.cgPath
    }
    
    deinit {
        stopAnimation()
    }
}
