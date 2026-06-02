//
//  ConfettiEmitterView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class ConfettiEmitterView: UIView {
    
    private let emitterLayer = CAEmitterLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupEmitter()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupEmitter()
    }
    
    private func setupEmitter() {
        backgroundColor = .clear
        isUserInteractionEnabled = false // Allow touches to pass through
        
        emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: -50)
        emitterLayer.emitterShape = .line
        emitterLayer.emitterSize = CGSize(width: bounds.width, height: 1)
        
        let colors: [(name: String, color: UIColor)] = [
            ("green", UIColor(red: 0.1, green: 0.8, blue: 0.4, alpha: 1.0)),
            ("pink", UIColor(red: 0.95, green: 0.2, blue: 0.8, alpha: 1.0)),
            ("blue", UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0)),
            ("gold", UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0))
        ]
        var cells: [CAEmitterCell] = []
        
        for item in colors {
            let cell = CAEmitterCell()
            cell.name = item.name
            cell.birthRate = 0
            cell.lifetime = 1.5
            cell.alphaSpeed = -1.0 // Fades out in 1 second
            cell.velocity = 200
            cell.velocityRange = 50
            cell.emissionLongitude = .pi
            cell.emissionRange = .pi / 4
            cell.spin = 2.0
            cell.spinRange = 1.0
            cell.scale = 0.5
            cell.scaleRange = 0.2
            
            // Create a small colored rectangle for the confetti particle
            cell.contents = createConfettiImage(color: item.color)?.cgImage
            
            cells.append(cell)
        }
        
        emitterLayer.emitterCells = cells
        layer.addSublayer(emitterLayer)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: -50)
        emitterLayer.emitterSize = CGSize(width: bounds.width, height: 1)
    }
    
    func shootMiniPopper() {
        // Massive full-screen green burst
        emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: bounds.midY)
        emitterLayer.emitterShape = .circle
        emitterLayer.emitterSize = CGSize(width: bounds.width, height: bounds.height)
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        emitterLayer.birthRate = 1.0
        
        if let cells = emitterLayer.emitterCells {
            for cell in cells {
                if cell.name == "green" {
                    cell.birthRate = 160 // Increased to 150-180 particles as requested
                    cell.velocity = 500 // Explode outwards
                    cell.velocityRange = 200
                    cell.yAcceleration = 200 // Slight pull down
                    cell.emissionLongitude = .pi * 2 // Shoot in all directions
                    cell.emissionRange = .pi * 2 // Full 360 spread
                    
                    cell.spin = 4.0
                    cell.spinRange = 2.0
                    cell.scale = 0.5
                    cell.scaleRange = 0.2
                    
                    cell.lifetime = 2.5
                    cell.alphaSpeed = -0.6 // Disappears in ~2.5s
                } else {
                    cell.birthRate = 0
                }
            }
            emitterLayer.emitterCells = cells
        }
        
        // Stop emitting almost instantly to prevent continuous emission
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.emitterLayer.birthRate = 0.0
        }
    }
    
    func shootPopper(from point: CGPoint) {
        // Real life party popper: shoots from bottom to top, gravity pulls it down
        emitterLayer.emitterPosition = point
        emitterLayer.emitterShape = .point
        emitterLayer.emitterSize = CGSize(width: 10, height: 10)
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        emitterLayer.birthRate = 1.0
        
        if let cells = emitterLayer.emitterCells {
            for cell in cells {
                cell.birthRate = 120
                cell.velocity = 700 // Shoots up
                cell.velocityRange = 250
                cell.yAcceleration = 400 // Gentle paper-like gravity
                cell.emissionLongitude = -.pi / 2 // Upwards
                cell.emissionRange = .pi / 4 // Spread out
                
                // Add tumbling/spinning
                cell.spin = 3.0
                cell.spinRange = 2.0
                cell.scale = 0.6
                cell.scaleRange = 0.3
                
                // Fade out properties
                cell.lifetime = 2.5 // Hang time
                cell.alphaSpeed = -0.6 // Faster fade so it finishes in ~2.5s
            }
            emitterLayer.emitterCells = cells
        }
        
        // Stop emitting after a very brief burst
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.emitterLayer.birthRate = 0.0
        }
    }
    
    func shootFireworks() {
        // Massive full screen fireworks!
        emitterLayer.emitterPosition = CGPoint(x: bounds.midX, y: bounds.midY)
        emitterLayer.emitterShape = .circle
        emitterLayer.emitterSize = CGSize(width: bounds.width, height: bounds.height)
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        emitterLayer.birthRate = 1.0
        
        if let cells = emitterLayer.emitterCells {
            for cell in cells {
                cell.birthRate = 250 // Huge amount
                cell.velocity = 500 // Explode outwards
                cell.velocityRange = 200
                cell.yAcceleration = 200 // Very slight pull down (like sparks)
                cell.emissionLongitude = .pi * 2 // Shoot in all directions
                cell.emissionRange = .pi * 2 // Full 360 spread
                cell.spin = 4.0
                cell.spinRange = 2.0
                cell.lifetime = 2.5 // Long lifetime
                cell.alphaSpeed = -0.6 // Faster fade
            }
            emitterLayer.emitterCells = cells
        }
        
        // Stop emitting after a burst
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.emitterLayer.birthRate = 0.0
        }
    }
    
    private func createConfettiImage(color: UIColor) -> UIImage? {
        let size = CGSize(width: 8, height: 8)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        color.setFill()
        UIBezierPath(rect: CGRect(origin: .zero, size: size)).fill()
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return image
    }
}
