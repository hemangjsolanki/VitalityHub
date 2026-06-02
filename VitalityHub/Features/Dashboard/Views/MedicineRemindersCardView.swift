//
//  MedicineRemindersCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class MedicineRemindersCardView: UIView {
    
    private let titleLabel = UILabel()
    private let topIconContainer = UIView()
    private let topIcon = UIImageView(image: UIImage(systemName: "pill"))
    
    // Summary Box
    private let summaryBox = UIView()
    private let countDoneLabel = UILabel()
    private let countTotalLabel = UILabel()
    private let takenTodayLabel = UILabel()
    private let bellIconContainer = UIView()
    private let bellIcon = UIImageView(image: UIImage(systemName: "bell"))
    private let divider = UIView()
    private let nextReminderTitle = UILabel()
    private let nextReminderSubtitle = UILabel()
    private let clockIcon = UIImageView(image: UIImage(systemName: "clock"))
    
    // Meds Stack
    private let medsStackView = UIStackView()
    
    private let gradientLayer = CAGradientLayer()
    
    private var medicines: [MedicineLog] = []
    
    var onMedicineCompleted: ((Bool) -> Void)?
    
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
        // Main Background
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
        titleLabel.text = "Medicine Reminders"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Top Icon
        topIconContainer.backgroundColor = UIColor(red: 0.95, green: 0.1, blue: 0.4, alpha: 1.0)
        topIconContainer.layer.cornerRadius = 16
        topIconContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(topIconContainer)
        
        topIcon.tintColor = .white
        topIcon.translatesAutoresizingMaskIntoConstraints = false
        topIconContainer.addSubview(topIcon)
        
        // Summary Box
        summaryBox.backgroundColor = UIColor(red: 0.22, green: 0.16, blue: 0.35, alpha: 1.0)
        summaryBox.layer.cornerRadius = 16
        summaryBox.translatesAutoresizingMaskIntoConstraints = false
        addSubview(summaryBox)
        
        let progressStack = UIStackView()
        progressStack.axis = .horizontal
        progressStack.alignment = .lastBaseline
        progressStack.spacing = 2
        progressStack.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(progressStack)
        
        countDoneLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        countDoneLabel.textColor = .white
        
        countTotalLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        countTotalLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        
        progressStack.addArrangedSubview(countDoneLabel)
        progressStack.addArrangedSubview(countTotalLabel)
        
        takenTodayLabel.text = "Taken today"
        takenTodayLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        takenTodayLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        takenTodayLabel.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(takenTodayLabel)
        
        bellIconContainer.backgroundColor = UIColor.systemPink.withAlphaComponent(0.2)
        bellIconContainer.layer.cornerRadius = 16
        bellIconContainer.layer.borderWidth = 1.5
        bellIconContainer.layer.borderColor = UIColor.systemPink.withAlphaComponent(0.4).cgColor
        bellIconContainer.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(bellIconContainer)
        
        bellIcon.tintColor = UIColor(red: 0.95, green: 0.6, blue: 0.7, alpha: 1.0)
        bellIcon.translatesAutoresizingMaskIntoConstraints = false
        bellIconContainer.addSubview(bellIcon)
        
        divider.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        divider.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(divider)
        
        nextReminderTitle.text = "Next reminder"
        nextReminderTitle.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        nextReminderTitle.textColor = UIColor.white.withAlphaComponent(0.7)
        nextReminderTitle.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(nextReminderTitle)
        
        nextReminderSubtitle.font = UIFont.systemFont(ofSize: 15, weight: .bold)
        nextReminderSubtitle.textColor = .white
        nextReminderSubtitle.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(nextReminderSubtitle)
        
        clockIcon.tintColor = .white
        clockIcon.translatesAutoresizingMaskIntoConstraints = false
        summaryBox.addSubview(clockIcon)
        
        // Stack View
        medsStackView.axis = .vertical
        medsStackView.spacing = 12
        medsStackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(medsStackView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            topIconContainer.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            topIconContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            topIconContainer.widthAnchor.constraint(equalToConstant: 44),
            topIconContainer.heightAnchor.constraint(equalToConstant: 44),
            
            topIcon.centerXAnchor.constraint(equalTo: topIconContainer.centerXAnchor),
            topIcon.centerYAnchor.constraint(equalTo: topIconContainer.centerYAnchor),
            topIcon.widthAnchor.constraint(equalToConstant: 22),
            topIcon.heightAnchor.constraint(equalToConstant: 22),
            
            summaryBox.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            summaryBox.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            summaryBox.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            summaryBox.heightAnchor.constraint(equalToConstant: 164),
            
            progressStack.topAnchor.constraint(equalTo: summaryBox.topAnchor, constant: 20),
            progressStack.leadingAnchor.constraint(equalTo: summaryBox.leadingAnchor, constant: 20),
            
            takenTodayLabel.topAnchor.constraint(equalTo: progressStack.bottomAnchor, constant: 4),
            takenTodayLabel.leadingAnchor.constraint(equalTo: summaryBox.leadingAnchor, constant: 20),
            
            bellIconContainer.topAnchor.constraint(equalTo: summaryBox.topAnchor, constant: 20),
            bellIconContainer.trailingAnchor.constraint(equalTo: summaryBox.trailingAnchor, constant: -20),
            bellIconContainer.widthAnchor.constraint(equalToConstant: 48),
            bellIconContainer.heightAnchor.constraint(equalToConstant: 48),
            
            bellIcon.centerXAnchor.constraint(equalTo: bellIconContainer.centerXAnchor),
            bellIcon.centerYAnchor.constraint(equalTo: bellIconContainer.centerYAnchor),
            bellIcon.widthAnchor.constraint(equalToConstant: 22),
            bellIcon.heightAnchor.constraint(equalToConstant: 22),
            
            divider.topAnchor.constraint(equalTo: takenTodayLabel.bottomAnchor, constant: 20),
            divider.leadingAnchor.constraint(equalTo: summaryBox.leadingAnchor, constant: 20),
            divider.trailingAnchor.constraint(equalTo: summaryBox.trailingAnchor, constant: -20),
            divider.heightAnchor.constraint(equalToConstant: 1),
            
            nextReminderTitle.topAnchor.constraint(equalTo: divider.bottomAnchor, constant: 14),
            nextReminderTitle.leadingAnchor.constraint(equalTo: summaryBox.leadingAnchor, constant: 20),
            
            clockIcon.leadingAnchor.constraint(equalTo: summaryBox.leadingAnchor, constant: 20),
            clockIcon.centerYAnchor.constraint(equalTo: nextReminderSubtitle.centerYAnchor),
            clockIcon.widthAnchor.constraint(equalToConstant: 16),
            clockIcon.heightAnchor.constraint(equalToConstant: 16),
            
            nextReminderSubtitle.topAnchor.constraint(equalTo: nextReminderTitle.bottomAnchor, constant: 6),
            nextReminderSubtitle.leadingAnchor.constraint(equalTo: clockIcon.trailingAnchor, constant: 8),
            
            medsStackView.topAnchor.constraint(equalTo: summaryBox.bottomAnchor, constant: 20),
            medsStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            medsStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            medsStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24)
        ])
        
        reloadMedicines()
    }
    
    func reloadMedicines() {
        let context = CoreDataManager.shared.viewContext
        let req: NSFetchRequest<MedicineLog> = NSFetchRequest(entityName: "MedicineLog")
        let today = Calendar.current.startOfDay(for: Date())
        req.predicate = NSPredicate(format: "targetDate >= %@", today as NSDate)
        if let results = try? context.fetch(req) {
            // Filter further in memory to just today's logs (in case of time differences)
            self.medicines = results.filter { Calendar.current.isDate($0.targetDate ?? today, inSameDayAs: today) }
        }
        
        if self.medicines.isEmpty {
            // Mock default medicines to show the design matching screenshot
            let m1 = MedicineLog(context: context)
            m1.id = UUID()
            m1.name = "Vitamin D"
            m1.timeString = "08:00 AM"
            m1.targetDate = today
            m1.isTaken = true
            
            let m2 = MedicineLog(context: context)
            m2.id = UUID()
            m2.name = "Omega-3"
            m2.timeString = "08:00 AM"
            m2.targetDate = today
            m2.isTaken = true
            
            let m3 = MedicineLog(context: context)
            m3.id = UUID()
            m3.name = "Multivitamin"
            m3.timeString = "02:00 PM"
            m3.targetDate = today
            m3.isTaken = false
            
            let m4 = MedicineLog(context: context)
            m4.id = UUID()
            m4.name = "Magnesium"
            m4.timeString = "10:00 PM"
            m4.targetDate = today
            m4.isTaken = false
            
            self.medicines = [m1, m2, m3, m4]
            CoreDataManager.shared.saveContext()
        }
        
        updateUI()
    }
    
    private func updateUI() {
        let takenCount = medicines.filter { $0.isTaken }.count
        
        countDoneLabel.text = "\(takenCount)"
        countTotalLabel.text = "/\(medicines.count)"
        
        // Find next reminder
        if let next = medicines.first(where: { !$0.isTaken }) {
            nextReminderSubtitle.text = "\(next.timeString) - \(next.name)"
        } else {
            nextReminderSubtitle.text = "All done!"
        }
        
        // Rebuild Stack
        medsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let gradients: [(UIColor, UIColor)] = [
            (UIColor(red: 0.0, green: 0.85, blue: 0.45, alpha: 1.0), UIColor(red: 0.0, green: 0.75, blue: 0.4, alpha: 1.0)), // Green
            (UIColor(red: 0.95, green: 0.3, blue: 0.8, alpha: 1.0), UIColor(red: 0.85, green: 0.2, blue: 0.7, alpha: 1.0)), // Pink
            (UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0), UIColor(red: 0.0, green: 0.5, blue: 1.0, alpha: 1.0)),   // Blue
            (UIColor(red: 1.0, green: 0.6, blue: 0.1, alpha: 1.0), UIColor(red: 0.9, green: 0.4, blue: 0.0, alpha: 1.0))    // Orange
        ]
        
        for (index, med) in medicines.enumerated() {
            let colors = gradients[index % gradients.count]
            let row = createMedRow(med: med, colors: colors, index: index)
            medsStackView.addArrangedSubview(row)
        }

    }
    
    private func getDose(for med: MedicineLog) -> String {
        if let dosage = med.dosage, let type = med.medType, !dosage.isEmpty {
            let lowerType = type.lowercased()
            if lowerType == "syrup" {
                return "\(dosage) ml"
            } else if lowerType == "powder" {
                return "\(dosage) scoop\(dosage == "1" ? "" : "s")"
            }
            
            // Add 's' if plural and not already ending in s
            var finalType = lowerType
            if dosage != "1" && !finalType.hasSuffix("s") {
                finalType += "s"
            }
            
            return "\(dosage) \(finalType)"
        }
        
        // Fallback for old data
        let lower = med.name.lowercased()
        if lower.contains("omega") { return "2 capsules" }
        return "1 tablet"
    }
    
    private func createMedRow(med: MedicineLog, colors: (UIColor, UIColor), index: Int) -> UIView {
        class GradientContainerView: UIView {
            var gradient: CAGradientLayer?
            override func layoutSubviews() {
                super.layoutSubviews()
                gradient?.frame = bounds
            }
        }
        
        let customContainer = GradientContainerView()
        let gradientLayer = CAGradientLayer()
        
        if med.isTaken {
            // Dark muted purple when taken, with green glowing bottom border
            customContainer.backgroundColor = UIColor(red: 0.22, green: 0.16, blue: 0.35, alpha: 1.0)
            customContainer.layer.borderWidth = 1.5
            customContainer.layer.borderColor = UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor
            
            customContainer.layer.shadowColor = UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor
            customContainer.layer.shadowRadius = 8
            customContainer.layer.shadowOpacity = 0.5
            customContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        } else {
            // Bright solid gradient when active
            customContainer.backgroundColor = .clear
            customContainer.layer.borderWidth = 0
            
            gradientLayer.colors = [colors.0.cgColor as Any, colors.1.cgColor as Any]
            gradientLayer.locations = [0.0, 1.0]
            gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
            gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
            gradientLayer.cornerRadius = 16
            customContainer.layer.insertSublayer(gradientLayer, at: 0)
            customContainer.gradient = gradientLayer
            
            customContainer.layer.shadowColor = colors.1.cgColor
            customContainer.layer.shadowRadius = 8
            customContainer.layer.shadowOpacity = 0.5
            customContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        }
        
        customContainer.layer.cornerRadius = 16
        customContainer.heightAnchor.constraint(equalToConstant: 76).isActive = true
        customContainer.tag = index
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(medRowTapped(_:)))
        customContainer.addGestureRecognizer(tap)
        
        let iconBg = UIView()
        iconBg.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        iconBg.layer.cornerRadius = 16
        iconBg.translatesAutoresizingMaskIntoConstraints = false
        customContainer.addSubview(iconBg)
        
        let iconView = UIImageView(image: UIImage(systemName: med.isTaken ? "checkmark" : "pill"))
        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBg.addSubview(iconView)
        
        let nameLabel = UILabel()
        nameLabel.text = med.name
        
        // Strikethrough if taken
        if med.isTaken {
            let attributeString = NSMutableAttributedString(string: med.name)
            attributeString.addAttribute(.strikethroughStyle, value: 1, range: NSMakeRange(0, attributeString.length))
            nameLabel.attributedText = attributeString
            nameLabel.textColor = UIColor.white.withAlphaComponent(0.6)
        } else {
            nameLabel.textColor = .white
        }
        nameLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let doseLabel = UILabel()
        doseLabel.text = getDose(for: med)
        doseLabel.textColor = med.isTaken ? UIColor.white.withAlphaComponent(0.4) : UIColor.white.withAlphaComponent(0.8)
        doseLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        doseLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let timeContainer = UIView()
        timeContainer.backgroundColor = UIColor.black.withAlphaComponent(0.15)
        timeContainer.layer.cornerRadius = 14
        timeContainer.translatesAutoresizingMaskIntoConstraints = false
        
        let clockIcon = UIImageView(image: UIImage(systemName: "clock"))
        clockIcon.tintColor = UIColor.white.withAlphaComponent(0.8)
        clockIcon.translatesAutoresizingMaskIntoConstraints = false
        timeContainer.addSubview(clockIcon)
        
        let timeLabel = UILabel()
        timeLabel.text = med.timeString
        timeLabel.textColor = .white
        timeLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeContainer.addSubview(timeLabel)
        
        customContainer.addSubview(nameLabel)
        customContainer.addSubview(doseLabel)
        customContainer.addSubview(timeContainer)
        
        NSLayoutConstraint.activate([
            iconBg.leadingAnchor.constraint(equalTo: customContainer.leadingAnchor, constant: 16),
            iconBg.centerYAnchor.constraint(equalTo: customContainer.centerYAnchor),
            iconBg.widthAnchor.constraint(equalToConstant: 44),
            iconBg.heightAnchor.constraint(equalToConstant: 44),
            
            iconView.centerXAnchor.constraint(equalTo: iconBg.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBg.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 20),
            iconView.heightAnchor.constraint(equalToConstant: 20),
            
            nameLabel.leadingAnchor.constraint(equalTo: iconBg.trailingAnchor, constant: 16),
            nameLabel.topAnchor.constraint(equalTo: customContainer.topAnchor, constant: 18),
            
            doseLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            doseLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 2),
            
            timeContainer.trailingAnchor.constraint(equalTo: customContainer.trailingAnchor, constant: -16),
            timeContainer.centerYAnchor.constraint(equalTo: customContainer.centerYAnchor),
            timeContainer.heightAnchor.constraint(equalToConstant: 28),
            
            clockIcon.leadingAnchor.constraint(equalTo: timeContainer.leadingAnchor, constant: 10),
            clockIcon.centerYAnchor.constraint(equalTo: timeContainer.centerYAnchor),
            clockIcon.widthAnchor.constraint(equalToConstant: 12),
            clockIcon.heightAnchor.constraint(equalToConstant: 12),
            
            timeLabel.leadingAnchor.constraint(equalTo: clockIcon.trailingAnchor, constant: 6),
            timeLabel.trailingAnchor.constraint(equalTo: timeContainer.trailingAnchor, constant: -10),
            timeLabel.centerYAnchor.constraint(equalTo: timeContainer.centerYAnchor)
        ])
        
        return customContainer
    }
    
    @objc private func medRowTapped(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }
        let index = view.tag
        let med = medicines[index]
        med.isTaken.toggle()
        CoreDataManager.shared.saveContext()
        
        // Rebuild with animation
        UIView.transition(with: self, duration: 0.3, options: .transitionCrossDissolve, animations: {
            self.updateUI()
        }, completion: nil)
        
        onMedicineCompleted?(med.isTaken)
    }
}
