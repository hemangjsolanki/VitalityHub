//
//  DailyProgressCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class DailyProgressCardView: UIView {
    
    let titleLabel = UILabel()
    let valueLabel = UILabel()
    let trendLabel = UILabel()
    let circularProgress = CircularProgressView()
    
    var onProgress100: (() -> Void)?
    private var lastScore: Float = -1.0
    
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
        layer.borderColor = UIColor.white.withAlphaComponent(0.1).cgColor
        
        // Title
        titleLabel.text = "Daily Progress"
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        titleLabel.textColor = .lightText
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Value
        valueLabel.text = "75%"
        valueLabel.font = UIFont.systemFont(ofSize: 42, weight: .bold)
        valueLabel.textColor = .white
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(valueLabel)
        
        // Trend
        trendLabel.text = "+12%"
        trendLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        trendLabel.textColor = .systemGreen
        trendLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(trendLabel)
        
        // Progress Ring
        circularProgress.trackColor = UIColor.white.withAlphaComponent(0.1)
        circularProgress.gradientColors = [
            UIColor(red: 0.7, green: 0.5, blue: 1.0, alpha: 1.0), // Light Purple
            UIColor(red: 0.4, green: 0.7, blue: 1.0, alpha: 1.0)  // Bright Blue
        ]
        circularProgress.setProgressWithAnimation(duration: 0.4, value: 0.75)
        circularProgress.translatesAutoresizingMaskIntoConstraints = false
        addSubview(circularProgress)
        
        // Glow
        circularProgress.layer.shadowColor = UIColor(red: 0.6, green: 0.3, blue: 1.0, alpha: 1.0).cgColor
        circularProgress.layer.shadowRadius = 15
        circularProgress.layer.shadowOpacity = 0.6
        circularProgress.layer.shadowOffset = .zero
        
        // Inner Fire Emoji
        let fireLabel = UILabel()
        fireLabel.text = "🔥"
        fireLabel.font = UIFont.systemFont(ofSize: 24)
        fireLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(fireLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            valueLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24),
            
            trendLabel.leadingAnchor.constraint(equalTo: valueLabel.trailingAnchor, constant: 8),
            trendLabel.bottomAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: -8),
            
            circularProgress.centerYAnchor.constraint(equalTo: centerYAnchor),
            circularProgress.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            circularProgress.widthAnchor.constraint(equalToConstant: 80),
            circularProgress.heightAnchor.constraint(equalToConstant: 80),
            
            fireLabel.centerXAnchor.constraint(equalTo: circularProgress.centerXAnchor),
            fireLabel.centerYAnchor.constraint(equalTo: circularProgress.centerYAnchor)
        ])
        
        reloadData()
    }
    
    func reloadData() {
        let today = Date()
        guard let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today) else { return }
        
        let todayScore = calculateScore(for: today)
        let yesterdayScore = calculateScore(for: yesterday)
        
        let todayPercentage = Int(todayScore * 100)
        let yesterdayPercentage = Int(yesterdayScore * 100)
        
        animatePercentageLabel(to: todayPercentage)
        circularProgress.setProgressWithAnimation(duration: 0.4, value: todayScore)
        
        // Trend
        if todayPercentage == 0 {
            trendLabel.text = "Get started!"
            trendLabel.textColor = .lightText
        } else if yesterdayPercentage == 0 {
            trendLabel.text = "New! ✨"
            trendLabel.textColor = .systemYellow
        } else {
            let diff = todayPercentage - yesterdayPercentage
            if diff > 0 {
                trendLabel.text = "+\(diff)%"
                trendLabel.textColor = .systemGreen
            } else if diff < 0 {
                trendLabel.text = "\(diff)%"
                trendLabel.textColor = .systemRed
            } else {
                trendLabel.text = "On track!"
                trendLabel.textColor = .lightText
            }
        }
        
        // Check for 100% completion
        if todayScore >= 1.0 && lastScore >= 0.0 && lastScore < 1.0 {
            onProgress100?()
        }
        lastScore = todayScore
    }
    
    private func calculateScore(for date: Date) -> Float {
        let context = CoreDataManager.shared.viewContext
        let startOfDay = Calendar.current.startOfDay(for: date)
        guard let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay) else { return 0 }
        
        // Water
        let reqW: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        reqW.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        let waterLogs = (try? context.fetch(reqW)) ?? []
        let totalOz = waterLogs.reduce(0) { $0 + $1.amountInOunces }
        let waterScore = min(1.0, Float(totalOz) / 3000.0) // 3000ml goal
        
        // Habits
        let reqH: NSFetchRequest<HabitLog> = NSFetchRequest(entityName: "HabitLog")
        reqH.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        let habitLogs = (try? context.fetch(reqH)) ?? []
        let habitsScore = habitLogs.isEmpty ? 0 : Float(habitLogs.filter { $0.isDone }.count) / Float(habitLogs.count)
        
        // Medicine
        let reqM: NSFetchRequest<MedicineLog> = NSFetchRequest(entityName: "MedicineLog")
        let allMedLogs = (try? context.fetch(reqM)) ?? []
        let medLogs = allMedLogs.filter { Calendar.current.isDate($0.targetDate ?? startOfDay, inSameDayAs: startOfDay) }
        let medScore = medLogs.isEmpty ? 0 : Float(medLogs.filter { $0.isTaken }.count) / Float(medLogs.count)
        
        // Sleep
        let reqS: NSFetchRequest<SleepLog> = NSFetchRequest(entityName: "SleepLog")
        reqS.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        let sleepLogs = (try? context.fetch(reqS)) ?? []
        let sleepTotal = sleepLogs.reduce(0) { $0 + $1.hours }
        let sleepScore = min(1.0, Float(sleepTotal) / 8.0) // 8h goal
        
        // Mood
        let reqMood: NSFetchRequest<MoodLog> = NSFetchRequest(entityName: "MoodLog")
        reqMood.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        let moodLogs = (try? context.fetch(reqMood)) ?? []
        let moodScore: Float = moodLogs.isEmpty ? 0.0 : 1.0
        
        // Average
        var components: [Float] = []
        if !habitLogs.isEmpty { components.append(habitsScore) }
        components.append(waterScore)
        components.append(medScore)
        components.append(sleepScore)
        components.append(moodScore)
        
        return components.isEmpty ? 0 : components.reduce(0, +) / Float(components.count)
    }
    
    private func animatePercentageLabel(to newPercentage: Int) {
        let currentString = valueLabel.text?.replacingOccurrences(of: "%", with: "") ?? "0"
        let startPercentage = Int(currentString) ?? 0
        
        guard startPercentage != newPercentage else {
            valueLabel.text = "\(newPercentage)%"
            return
        }
        
        // Smooth cross-dissolve with a subtle scale pop instead of counting numbers
        UIView.transition(with: valueLabel, duration: 0.3, options: .transitionCrossDissolve, animations: {
            self.valueLabel.text = "\(newPercentage)%"
        }, completion: nil)
        
        // Add a nice pop bounce animation to the entire label
        UIView.animate(withDuration: 0.15, animations: {
            self.valueLabel.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
        }) { _ in
            UIView.animate(withDuration: 0.25, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
                self.valueLabel.transform = .identity
            }, completion: nil)
        }
    }
}
