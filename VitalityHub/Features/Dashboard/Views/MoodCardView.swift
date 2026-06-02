//
//  MoodCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class MoodCardView: UIView {
    
    private let titleLabel = UILabel()
    private let actionButton = UIView()
    private let actionIcon = UIImageView()
    private let questionLabel = UILabel()
    
    var onMoodChanged: (() -> Void)?
    
    private let emojiStack = UIStackView()
    private let heatmapContainer = UIView()
    private let gradientLayer = CAGradientLayer()
    
    private let emojis = ["😢", "😐", "😊", "😄", "🤩"]
    private var emojiContainers = [UIView]()
    private var emojiButtons = [UIButton]()
    private var emojiDots = [UIView]()
    
    // Status Pill
    private let statusContainer = UIView()
    private let statusLabel = UILabel()
    private let statusGradient = CAGradientLayer()
    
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
        statusGradient.frame = statusContainer.bounds
        
        if let actionGradient = actionButton.layer.sublayers?.first as? CAGradientLayer {
            actionGradient.frame = actionButton.bounds
        }
    }
    
    private func setup() {
        gradientLayer.colors = [
            UIColor(red: 0.28, green: 0.18, blue: 0.45, alpha: 1.0).cgColor,
            UIColor(red: 0.18, green: 0.10, blue: 0.35, alpha: 1.0).cgColor
        ]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.cornerRadius = 24
        layer.insertSublayer(gradientLayer, at: 0)
        
        layer.cornerRadius = 24
        layer.borderWidth = 1
        layer.borderColor = UIColor.white.withAlphaComponent(0.05).cgColor
        
        // Title
        titleLabel.text = "Today's Mood"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Action Button
        actionButton.layer.cornerRadius = 16
        actionButton.clipsToBounds = true
        actionButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(actionButton)
        
        let actionGrad = CAGradientLayer()
        actionGrad.colors = [
            UIColor(red: 1.0, green: 0.6, blue: 0.0, alpha: 1.0).cgColor,
            UIColor(red: 1.0, green: 0.4, blue: 0.0, alpha: 1.0).cgColor
        ]
        actionButton.layer.insertSublayer(actionGrad, at: 0)
        
        actionIcon.image = UIImage(systemName: "face.smiling")
        actionIcon.tintColor = .white
        actionIcon.contentMode = .scaleAspectFit
        actionIcon.translatesAutoresizingMaskIntoConstraints = false
        actionButton.addSubview(actionIcon)
        
        // Question Label
        questionLabel.text = "How are you feeling?"
        questionLabel.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        questionLabel.textColor = .white
        questionLabel.textAlignment = .center
        questionLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(questionLabel)
        
        // Emoji Stack
        emojiStack.axis = .horizontal
        emojiStack.distribution = .equalSpacing
        emojiStack.spacing = 16
        emojiStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(emojiStack)
        
        for (i, emoji) in emojis.enumerated() {
            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            container.widthAnchor.constraint(equalToConstant: 55).isActive = true
            container.heightAnchor.constraint(equalToConstant: 65).isActive = true
            
            let btnBg = UIView()
            btnBg.backgroundColor = UIColor.white.withAlphaComponent(0.06)
            btnBg.layer.cornerRadius = 18
            btnBg.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(btnBg)
            
            let btn = UIButton(type: .system)
            btn.setTitle(emoji, for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 34)
            btn.tag = i
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.addTarget(self, action: #selector(emojiTapped(_:)), for: .touchUpInside)
            container.addSubview(btn)
            
            let dot = UIView()
            dot.backgroundColor = .white
            dot.layer.cornerRadius = 4
            dot.isHidden = true
            dot.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(dot)
            
            NSLayoutConstraint.activate([
                btnBg.topAnchor.constraint(equalTo: container.topAnchor),
                btnBg.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                btnBg.widthAnchor.constraint(equalToConstant: 55),
                btnBg.heightAnchor.constraint(equalToConstant: 55),
                
                btn.centerXAnchor.constraint(equalTo: btnBg.centerXAnchor),
                btn.centerYAnchor.constraint(equalTo: btnBg.centerYAnchor),
                
                dot.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                dot.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                dot.widthAnchor.constraint(equalToConstant: 8),
                dot.heightAnchor.constraint(equalToConstant: 8)
            ])
            
            emojiStack.addArrangedSubview(container)
            emojiContainers.append(btnBg)
            emojiButtons.append(btn)
            emojiDots.append(dot)
        }
        
        // Status Pill
        statusContainer.layer.cornerRadius = 18
        statusContainer.clipsToBounds = true
        statusContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(statusContainer)
        
        statusGradient.colors = [UIColor.red.cgColor, UIColor.systemRed.cgColor]
        statusGradient.startPoint = CGPoint(x: 0, y: 0.5)
        statusGradient.endPoint = CGPoint(x: 1, y: 0.5)
        statusContainer.layer.insertSublayer(statusGradient, at: 0)
        
        statusLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusContainer.addSubview(statusLabel)
        
        // Heatmap Container
        heatmapContainer.backgroundColor = UIColor.white.withAlphaComponent(0.04)
        heatmapContainer.layer.cornerRadius = 20
        heatmapContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(heatmapContainer)
        
        let heatmapTitle = UILabel()
        heatmapTitle.text = "Last 28 days"
        heatmapTitle.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        heatmapTitle.textColor = .lightText
        heatmapTitle.translatesAutoresizingMaskIntoConstraints = false
        heatmapContainer.addSubview(heatmapTitle)
        
        // Heatmap Grid
        let gridStack = UIStackView()
        gridStack.axis = .vertical
        gridStack.distribution = .fillEqually
        gridStack.spacing = 6
        gridStack.translatesAutoresizingMaskIntoConstraints = false
        heatmapContainer.addSubview(gridStack)
        
        let themeColors: [UIColor] = [
            UIColor(red: 0.95, green: 0.2, blue: 0.2, alpha: 1.0), // Red
            UIColor(red: 0.95, green: 0.5, blue: 0.0, alpha: 1.0), // Orange
            UIColor(red: 0.9, green: 0.7, blue: 0.0, alpha: 1.0), // Yellow
            UIColor(red: 0.1, green: 0.8, blue: 0.3, alpha: 1.0), // Green
            UIColor(red: 0.9, green: 0.2, blue: 0.6, alpha: 1.0)  // Pink
        ]
        
        for _ in 0..<4 {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually
            rowStack.spacing = 6
            for _ in 0..<7 {
                let cell = UIView()
                let randIndex = Int.random(in: 0..<5)
                cell.backgroundColor = themeColors[randIndex]
                cell.layer.cornerRadius = 8
                
                let cellEmoji = UILabel()
                cellEmoji.text = emojis[randIndex]
                cellEmoji.font = UIFont.systemFont(ofSize: 14)
                cellEmoji.translatesAutoresizingMaskIntoConstraints = false
                cell.addSubview(cellEmoji)
                
                NSLayoutConstraint.activate([
                    cellEmoji.centerXAnchor.constraint(equalTo: cell.centerXAnchor),
                    cellEmoji.centerYAnchor.constraint(equalTo: cell.centerYAnchor)
                ])
                
                rowStack.addArrangedSubview(cell)
            }
            gridStack.addArrangedSubview(rowStack)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            actionButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            actionButton.widthAnchor.constraint(equalToConstant: 44),
            actionButton.heightAnchor.constraint(equalToConstant: 44),
            
            actionIcon.centerXAnchor.constraint(equalTo: actionButton.centerXAnchor),
            actionIcon.centerYAnchor.constraint(equalTo: actionButton.centerYAnchor),
            actionIcon.widthAnchor.constraint(equalToConstant: 24),
            actionIcon.heightAnchor.constraint(equalToConstant: 24),
            
            questionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 45),
            questionLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            emojiStack.topAnchor.constraint(equalTo: questionLabel.bottomAnchor, constant: 25),
            emojiStack.centerXAnchor.constraint(equalTo: centerXAnchor),
            
            statusContainer.topAnchor.constraint(equalTo: emojiStack.bottomAnchor, constant: 25),
            statusContainer.centerXAnchor.constraint(equalTo: centerXAnchor),
            statusContainer.widthAnchor.constraint(equalToConstant: 160),
            statusContainer.heightAnchor.constraint(equalToConstant: 36),
            
            statusLabel.centerXAnchor.constraint(equalTo: statusContainer.centerXAnchor),
            statusLabel.centerYAnchor.constraint(equalTo: statusContainer.centerYAnchor),
            
            heatmapContainer.topAnchor.constraint(equalTo: statusContainer.bottomAnchor, constant: 35),
            heatmapContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            heatmapContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            heatmapContainer.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            heatmapContainer.heightAnchor.constraint(equalToConstant: 180),
            
            heatmapTitle.topAnchor.constraint(equalTo: heatmapContainer.topAnchor, constant: 14),
            heatmapTitle.leadingAnchor.constraint(equalTo: heatmapContainer.leadingAnchor, constant: 16),
            
            gridStack.topAnchor.constraint(equalTo: heatmapTitle.bottomAnchor, constant: 14),
            gridStack.leadingAnchor.constraint(equalTo: heatmapContainer.leadingAnchor, constant: 16),
            gridStack.trailingAnchor.constraint(equalTo: heatmapContainer.trailingAnchor, constant: -16),
            gridStack.bottomAnchor.constraint(equalTo: heatmapContainer.bottomAnchor, constant: -16)
        ])
        
        loadMood()
    }
    
    @objc private func emojiTapped(_ sender: UIButton) {
        let index = sender.tag
        
        updateEmojiSelection(selectedIndex: index)
        
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let req: NSFetchRequest<MoodLog> = NSFetchRequest(entityName: "MoodLog")
        req.predicate = NSPredicate(format: "date == %@", today as NSDate)
        
        if let existing = try? context.fetch(req).first {
            existing.moodIndex = Int16(index)
        } else {
            let newMood = MoodLog(context: context)
            newMood.id = UUID()
            newMood.date = today
            newMood.moodIndex = Int16(index)
        }
        CoreDataManager.shared.saveContext()
        onMoodChanged?()
    }
    
    private func loadMood() {
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let req: NSFetchRequest<MoodLog> = NSFetchRequest(entityName: "MoodLog")
        req.predicate = NSPredicate(format: "date == %@", today as NSDate)
        
        if let existing = try? context.fetch(req).first {
            updateEmojiSelection(selectedIndex: Int(existing.moodIndex))
        } else {
            updateEmojiSelection(selectedIndex: 2) // Default Good
        }
    }
    
    private func updateEmojiSelection(selectedIndex: Int) {
        for (i, bg) in emojiContainers.enumerated() {
            UIView.animate(withDuration: 0.3) {
                if i == selectedIndex {
                    bg.layer.borderWidth = 2
                    bg.layer.borderColor = UIColor.white.withAlphaComponent(0.8).cgColor
                    bg.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
                    bg.backgroundColor = UIColor.white.withAlphaComponent(0.15)
                    self.emojiDots[i].isHidden = false
                } else {
                    bg.layer.borderWidth = 0
                    bg.transform = .identity
                    bg.backgroundColor = UIColor.white.withAlphaComponent(0.06)
                    self.emojiDots[i].isHidden = true
                }
            }
        }
        
        let statuses = ["Feeling Sad!", "Feeling Okay!", "Feeling Good!", "Feeling Great!", "Feeling Amazing!"]
        statusLabel.text = statuses[selectedIndex]
        
        let colors: [[CGColor]] = [
            [UIColor(red: 1.0, green: 0.2, blue: 0.2, alpha: 1.0).cgColor, UIColor(red: 0.8, green: 0.0, blue: 0.0, alpha: 1.0).cgColor], // Sad - Red
            [UIColor(red: 1.0, green: 0.6, blue: 0.0, alpha: 1.0).cgColor, UIColor(red: 1.0, green: 0.4, blue: 0.0, alpha: 1.0).cgColor], // Okay - Orange
            [UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0).cgColor, UIColor(red: 0.9, green: 0.6, blue: 0.0, alpha: 1.0).cgColor], // Good - Yellow
            [UIColor(red: 0.2, green: 0.9, blue: 0.4, alpha: 1.0).cgColor, UIColor(red: 0.0, green: 0.7, blue: 0.2, alpha: 1.0).cgColor], // Great - Green
            [UIColor(red: 1.0, green: 0.2, blue: 0.6, alpha: 1.0).cgColor, UIColor(red: 0.8, green: 0.0, blue: 0.4, alpha: 1.0).cgColor]  // Amazing - Pink
        ]
        
        statusGradient.colors = colors[selectedIndex]
        
        statusContainer.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
            self.statusContainer.transform = .identity
        })
    }
}
