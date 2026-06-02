//
//  DailyHabitsCardView.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class DailyHabitsCardView: UIView {
    
    private let titleLabel = UILabel()
    
    // Progress UI
    private let progressContainer = UIView()
    private let countDoneLabel = UILabel()
    private let countTotalLabel = UILabel()
    private let percentLabel = UILabel()
    private let completeLabel = UILabel()
    private let progressBar = UIProgressView(progressViewStyle: .bar)
    
    private let habitsStack = UIStackView()
    
    // CoreData matching
    private var habitsData: [(habit: Habit, isDone: Bool)] = []
    
    private let gradientLayer = CAGradientLayer()
    
    var onAddHabit: (() -> Void)?
    var onHabitCompleted: ((UIView) -> Void)?
    var onAllHabitsCompleted: (() -> Void)?
    var onHabitToggled: ((Bool) -> Void)?
    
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
        titleLabel.text = "Daily Habits"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Add Button (Green circle with checkmark)
        let addButton = UIButton(type: .system)
        addButton.setImage(UIImage(systemName: "checkmark.circle"), for: .normal)
        addButton.tintColor = .white
        addButton.backgroundColor = UIColor(red: 0.05, green: 0.8, blue: 0.35, alpha: 1.0)
        addButton.layer.cornerRadius = 16
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        addSubview(addButton)
        
        // Progress Container
        progressContainer.backgroundColor = UIColor(red: 0.22, green: 0.16, blue: 0.35, alpha: 1.0)
        progressContainer.layer.cornerRadius = 16
        progressContainer.translatesAutoresizingMaskIntoConstraints = false
        addSubview(progressContainer)
        
        let leftProgressStack = UIStackView()
        leftProgressStack.axis = .horizontal
        leftProgressStack.alignment = .lastBaseline
        leftProgressStack.spacing = 2
        leftProgressStack.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(leftProgressStack)
        
        countDoneLabel.font = UIFont.systemFont(ofSize: 34, weight: .bold)
        countDoneLabel.textColor = .white
        
        countTotalLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        countTotalLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        
        leftProgressStack.addArrangedSubview(countDoneLabel)
        leftProgressStack.addArrangedSubview(countTotalLabel)
        
        let rightProgressStack = UIStackView()
        rightProgressStack.axis = .vertical
        rightProgressStack.alignment = .trailing
        rightProgressStack.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(rightProgressStack)
        
        percentLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        percentLabel.textColor = .white
        
        completeLabel.text = "Complete"
        completeLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        completeLabel.textColor = UIColor.white.withAlphaComponent(0.8)
        
        rightProgressStack.addArrangedSubview(percentLabel)
        rightProgressStack.addArrangedSubview(completeLabel)
        
        progressBar.progressTintColor = UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0)
        progressBar.trackTintColor = UIColor.white.withAlphaComponent(0.1)
        progressBar.layer.cornerRadius = 4
        progressBar.clipsToBounds = true
        progressBar.translatesAutoresizingMaskIntoConstraints = false
        progressContainer.addSubview(progressBar)
        
        // Habits Stack
        habitsStack.axis = .vertical
        habitsStack.spacing = 12
        habitsStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(habitsStack)
        
        reloadHabits()
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            
            addButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            addButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            addButton.widthAnchor.constraint(equalToConstant: 44),
            addButton.heightAnchor.constraint(equalToConstant: 44),
            
            progressContainer.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            progressContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            progressContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            
            leftProgressStack.leadingAnchor.constraint(equalTo: progressContainer.leadingAnchor, constant: 20),
            leftProgressStack.topAnchor.constraint(equalTo: progressContainer.topAnchor, constant: 16),
            
            rightProgressStack.trailingAnchor.constraint(equalTo: progressContainer.trailingAnchor, constant: -20),
            rightProgressStack.topAnchor.constraint(equalTo: progressContainer.topAnchor, constant: 16),
            
            progressBar.leadingAnchor.constraint(equalTo: progressContainer.leadingAnchor, constant: 20),
            progressBar.trailingAnchor.constraint(equalTo: progressContainer.trailingAnchor, constant: -20),
            progressBar.topAnchor.constraint(equalTo: leftProgressStack.bottomAnchor, constant: 12),
            progressBar.bottomAnchor.constraint(equalTo: progressContainer.bottomAnchor, constant: -20),
            progressBar.heightAnchor.constraint(equalToConstant: 8),
            
            habitsStack.topAnchor.constraint(equalTo: progressContainer.bottomAnchor, constant: 20),
            habitsStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            habitsStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            habitsStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -24)
        ])
    }
    
    private func getEmoji(for habit: Habit) -> String {
        if !habit.emoji.isEmpty { return habit.emoji }
        let lower = habit.name.lowercased()
        if lower.contains("workout") || lower.contains("exercise") { return "💪" }
        if lower.contains("meditat") { return "🧘‍♂️" }
        if lower.contains("read") { return "📚" }
        if lower.contains("breakfast") || lower.contains("eat") { return "🥗" }
        if lower.contains("water") { return "💧" }
        return "✨" // default
    }
    
    private func calculateStreak(for name: String) -> Int {
        let context = CoreDataManager.shared.viewContext
        let req = NSFetchRequest<HabitLog>(entityName: "HabitLog")
        req.predicate = NSPredicate(format: "name == %@", name)
        req.sortDescriptors = [NSSortDescriptor(key: "date", ascending: true)]
        req.fetchLimit = 1
        
        if let log = try? context.fetch(req).first {
            let components = Calendar.current.dateComponents([.day], from: log.date, to: Date())
            return max(1, (components.day ?? 0) + 1)
        }
        return 1
    }
    
    private func createHabitRow(habit: Habit, isDone: Bool, index: Int) -> UIView {
        let row = UIView()
        row.backgroundColor = UIColor(red: 0.22, green: 0.16, blue: 0.35, alpha: 1.0)
        row.layer.cornerRadius = 16
        row.layer.borderWidth = 1.5
        row.layer.borderColor = isDone ? UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor : UIColor.white.withAlphaComponent(0.05).cgColor
        
        if isDone {
            row.layer.shadowColor = UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor
            row.layer.shadowRadius = 8
            row.layer.shadowOpacity = 0.5
            row.layer.shadowOffset = CGSize(width: 0, height: 4)
        } else {
            row.layer.shadowOpacity = 0
        }
        
        row.heightAnchor.constraint(equalToConstant: 64).isActive = true
        row.setContentCompressionResistancePriority(.required, for: .vertical)
        row.tag = index
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(habitTapped(_:)))
        row.addGestureRecognizer(tap)
        
        let checkCircle = UIView()
        checkCircle.layer.cornerRadius = 13
        checkCircle.layer.borderWidth = isDone ? 0 : 2
        checkCircle.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        checkCircle.backgroundColor = isDone ? UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0) : .clear
        checkCircle.tag = 99
        checkCircle.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(checkCircle)
        
        let checkIcon = UIImageView(image: UIImage(systemName: "checkmark"))
        checkIcon.tintColor = .white
        checkIcon.contentMode = .scaleAspectFit
        checkIcon.isHidden = !isDone
        checkIcon.tag = 100
        checkIcon.translatesAutoresizingMaskIntoConstraints = false
        checkCircle.addSubview(checkIcon)
        
        let label = UILabel()
        label.text = "\(getEmoji(for: habit))  \(habit.name)"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .white
        label.tag = 98
        
        if isDone {
            let attr = NSMutableAttributedString(string: label.text ?? "")
            attr.addAttribute(.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attr.length))
            attr.addAttribute(.foregroundColor, value: UIColor.white.withAlphaComponent(0.5), range: NSRange(location: 0, length: attr.length))
            label.attributedText = attr
        }
        
        label.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(label)
        
        // Streak Pill
        let streakPill = UIView()
        streakPill.backgroundColor = UIColor(red: 0.6, green: 0.3, blue: 0.1, alpha: 0.3)
        streakPill.layer.cornerRadius = 12
        streakPill.translatesAutoresizingMaskIntoConstraints = false
        row.addSubview(streakPill)
        
        let streakLabel = UILabel()
        let streak = calculateStreak(for: habit.name)
        streakLabel.text = "🔥 \(streak)"
        streakLabel.font = UIFont.systemFont(ofSize: 13, weight: .bold)
        streakLabel.textColor = UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
        streakLabel.translatesAutoresizingMaskIntoConstraints = false
        streakPill.addSubview(streakLabel)
        
        NSLayoutConstraint.activate([
            checkCircle.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 20),
            checkCircle.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            checkCircle.widthAnchor.constraint(equalToConstant: 26),
            checkCircle.heightAnchor.constraint(equalToConstant: 26),
            
            checkIcon.centerXAnchor.constraint(equalTo: checkCircle.centerXAnchor),
            checkIcon.centerYAnchor.constraint(equalTo: checkCircle.centerYAnchor),
            checkIcon.widthAnchor.constraint(equalToConstant: 12),
            checkIcon.heightAnchor.constraint(equalToConstant: 12),
            
            label.leadingAnchor.constraint(equalTo: checkCircle.trailingAnchor, constant: 16),
            label.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            
            streakPill.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -20),
            streakPill.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            streakPill.heightAnchor.constraint(equalToConstant: 26),
            
            streakLabel.leadingAnchor.constraint(equalTo: streakPill.leadingAnchor, constant: 10),
            streakLabel.trailingAnchor.constraint(equalTo: streakPill.trailingAnchor, constant: -10),
            streakLabel.centerYAnchor.constraint(equalTo: streakPill.centerYAnchor)
        ])
        
        return row
    }
    
    @objc private func habitTapped(_ sender: UITapGestureRecognizer) {
        guard let view = sender.view else { return }
        let index = view.tag
        
        habitsData[index].isDone.toggle()
        let isDone = habitsData[index].isDone
        
        let habit = habitsData[index].habit
        let habitTitle = habit.name
        
        // UI Animation
        UIView.animate(withDuration: 0.3) {
            view.layer.borderColor = isDone ? UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor : UIColor.white.withAlphaComponent(0.05).cgColor
            if isDone {
                view.layer.shadowColor = UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0).cgColor
                view.layer.shadowRadius = 8
                view.layer.shadowOpacity = 0.5
                view.layer.shadowOffset = CGSize(width: 0, height: 4)
            } else {
                view.layer.shadowOpacity = 0
            }
        }
        
        if let label = view.viewWithTag(98) as? UILabel {
            let attr = NSMutableAttributedString(string: "\(getEmoji(for: habit))  \(habitTitle)")
            if isDone {
                attr.addAttribute(.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attr.length))
                attr.addAttribute(.foregroundColor, value: UIColor.white.withAlphaComponent(0.5), range: NSRange(location: 0, length: attr.length))
            } else {
                attr.addAttribute(.foregroundColor, value: UIColor.white, range: NSRange(location: 0, length: attr.length))
            }
            label.attributedText = attr
        }
        
        if let checkCircle = view.viewWithTag(99) {
            let checkIcon = checkCircle.viewWithTag(100) as? UIImageView
            
            UIView.transition(with: checkCircle, duration: 0.3, options: .transitionCrossDissolve, animations: {
                checkCircle.layer.borderWidth = isDone ? 0 : 2
                checkCircle.backgroundColor = isDone ? UIColor(red: 0.05, green: 0.8, blue: 0.45, alpha: 1.0) : .clear
                checkIcon?.isHidden = !isDone
            }, completion: nil)
            if isDone {
                checkCircle.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
                    checkCircle.transform = .identity
                })
                
                let doneCount = habitsData.filter { $0.isDone }.count
                if doneCount == habitsData.count {
                    onAllHabitsCompleted?()
                } else {
                    onHabitCompleted?(view)
                }
            }
        }
        
        saveHabits()
        updateProgressUI()
        onHabitToggled?(isDone)
    }
    
    private func updateProgressUI() {
        let total = habitsData.count
        let done = habitsData.filter { $0.isDone }.count
        let progress = total > 0 ? Float(done) / Float(total) : 0
        let percentage = Int(progress * 100)
        
        countDoneLabel.text = "\(done)"
        countTotalLabel.text = "/\(total)"
        percentLabel.text = "\(percentage)%"
        
        progressBar.setProgress(progress, animated: true)
    }
    
    func reloadHabits() {
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        let weekday = Calendar.current.component(.weekday, from: today)
        
        // 1. Fetch Habit Schedules
        let habitReq: NSFetchRequest<Habit> = NSFetchRequest(entityName: "Habit")
        let habits = (try? context.fetch(habitReq)) ?? []
        
        // Filter to active today
        var activeHabits: [Habit] = []
        for h in habits {
            if h.isDaily {
                activeHabits.append(h)
            } else if let days = h.activeDays {
                let activeDayInts = days.split(separator: ",").compactMap { Int($0) }
                if activeDayInts.contains(weekday) {
                    activeHabits.append(h)
                }
            }
        }
        
        // 2. Fetch Habit Logs for Today
        let req: NSFetchRequest<HabitLog> = NSFetchRequest(entityName: "HabitLog")
        req.predicate = NSPredicate(format: "date == %@", today as NSDate)
        let logs = (try? context.fetch(req)) ?? []
        
        habitsData.removeAll()
        
        if activeHabits.isEmpty {
            // Setup default habits on first launch
            let defaults = [
                ("Morning workout", "💪"),
                ("Meditation", "🧘‍♂️"),
                ("Read for 30 min", "📚"),
                ("Healthy breakfast", "🥗")
            ]
            for (index, template) in defaults.enumerated() {
                let h = Habit(context: context)
                h.id = UUID()
                h.name = template.0
                h.emoji = template.1
                h.isDaily = true
                h.activeDays = ""
                h.createdAt = Date().addingTimeInterval(-Double(index * 60))
                activeHabits.append(h)
            }
            CoreDataManager.shared.saveContext()
        }
        
        // Merge them
        for habit in activeHabits.sorted(by: { $0.createdAt < $1.createdAt }) {
            let isDone = logs.first(where: { $0.name == habit.name })?.isDone ?? false
            habitsData.append((habit: habit, isDone: isDone))
        }
        
        // Save initial state if log didn't exist
        if activeHabits.count > logs.count {
            saveHabits() // Creates logs for habits that don't have them today
        }
        
        // Rebuild UI
        for v in habitsStack.arrangedSubviews {
            v.removeFromSuperview()
        }
        
        for (index, data) in habitsData.enumerated() {
            let row = createHabitRow(habit: data.habit, isDone: data.isDone, index: index)
            habitsStack.addArrangedSubview(row)
        }
        
        updateProgressUI()
    }
    
    private func saveHabits() {
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let req: NSFetchRequest<HabitLog> = NSFetchRequest(entityName: "HabitLog")
        req.predicate = NSPredicate(format: "date == %@", today as NSDate)
        
        if let logs = try? context.fetch(req) {
            for log in logs {
                context.delete(log)
            }
        }
        
        for data in habitsData {
            let log = HabitLog(context: context)
            log.id = UUID()
            log.name = data.habit.name
            log.date = today
            log.isDone = data.isDone
        }
        
        CoreDataManager.shared.saveContext()
    }
    
    @objc private func addButtonTapped() {
        onAddHabit?()
    }
}
