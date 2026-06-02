//
//  DashboardViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

struct Metric {
    let title: String
    let value: String
    let progress: Float
    let color: UIColor
}

class DashboardViewController: UIViewController {

    private let backgroundView = GradientBackgroundView()
    private let scrollView = UIScrollView()
    private let stackView = UIStackView()
    private let headerView = HeaderView()
    
    // Cards
    private let dailyProgressCard = DailyProgressCardView()
    private let waterCard = WaterIntakeCardView()
    private let sleepCard = SleepQualityCardView()
    private let moodCard = MoodCardView()
    private let habitsCard = DailyHabitsCardView()
    private let medicineCard = MedicineRemindersCardView()
    
    // Core Data Manager
    private let coreDataManager = CoreDataManager.shared
    
    private let confettiView = ConfettiEmitterView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        HealthKitManager.shared.requestAuthorization { [weak self] success, error in
            DispatchQueue.main.async {
                self?.fetchData()
            }
        }
        setupUI()
        fetchData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchData()
        animateCardsIn()
    }
    
    private func animateCardsIn() {
        for (index, view) in stackView.arrangedSubviews.enumerated() {
            view.transform = CGAffineTransform(translationX: 0, y: 50)
            view.alpha = 0
            
            UIView.animate(withDuration: 0.6, delay: Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
                view.transform = .identity
                view.alpha = 1
            }, completion: nil)
        }
    }
    
    func scrollToTop() {
        scrollView.setContentOffset(.zero, animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        confettiView.frame = view.bounds
    }
    
    private func setupUI() {
        // Global Background
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        
        // ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.clipsToBounds = false
        view.addSubview(scrollView)
        
        // Confetti View
        confettiView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(confettiView)
        
        // StackView
        stackView.axis = .vertical
        stackView.spacing = 24
        stackView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stackView)
        
        // Header
        headerView.translatesAutoresizingMaskIntoConstraints = false
        
        // Build Stack
        stackView.addArrangedSubview(headerView)
        stackView.addArrangedSubview(dailyProgressCard)
        stackView.addArrangedSubview(waterCard)
        stackView.addArrangedSubview(sleepCard)
        stackView.addArrangedSubview(moodCard)
        stackView.addArrangedSubview(habitsCard)
        stackView.addArrangedSubview(medicineCard)
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -80),
            
            stackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 16),
            stackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -20),
            stackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor)
        ])
        
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20)
        
        headerView.notificationButton.addTarget(self, action: #selector(notificationsTapped), for: .touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(updateBadge), name: NSNotification.Name("BadgeCountReset"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(showNotificationsScreen), name: NSNotification.Name("ShowNotifications"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(fetchData), name: NSNotification.Name("CoreDataDidUpdate"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(updateBadge), name: UIApplication.willEnterForegroundNotification, object: nil)
        updateBadge()
        
        // Set up card actions
        let waterTap = UITapGestureRecognizer(target: self, action: #selector(waterTapped))
        waterCard.isUserInteractionEnabled = true
        waterCard.addGestureRecognizer(waterTap)
        
        waterCard.onWaterChanged = { [weak self] in
            self?.fetchData()
        }
        
        sleepCard.actionButton.addTarget(self, action: #selector(sleepTapped), for: .touchUpInside)
        
        moodCard.onMoodChanged = { [weak self] in
            self?.fetchData()
        }
        
        dailyProgressCard.onProgress100 = { [weak self] in
            self?.confettiView.shootFireworks()
        }
        
        resetTodayData() // Clear seeded data so user sees 0%
        
        habitsCard.onAddHabit = { [weak self] in
            let addVC = AddHabitViewController()
            addVC.onSave = {
                self?.fetchData()
            }
            if let sheet = addVC.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = true
            }
            self?.present(addVC, animated: true)
        }
        
        habitsCard.onHabitCompleted = { [weak self] view in
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
            
            if let confetti = self?.confettiView {
                confetti.shootMiniPopper()
            }
        }
        
        habitsCard.onHabitToggled = { [weak self] isDone in
            if isDone {
                self?.confettiView.shootMiniPopper()
            }
            self?.fetchData()
        }
        
        medicineCard.onMedicineCompleted = { [weak self] isTaken in
            if isTaken {
                self?.confettiView.shootMiniPopper()
            }
            self?.fetchData()
        }
        
        habitsCard.onAllHabitsCompleted = { [weak self] in
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            if let confetti = self?.confettiView {
                let center = CGPoint(x: confetti.bounds.midX, y: confetti.bounds.maxY)
                confetti.shootPopper(from: center)
            }
        }

    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func notificationsTapped() {
        showNotificationsScreen()
    }
    
    @objc private func showNotificationsScreen() {
        let notifsVC = NotificationsViewController()
        notifsVC.modalPresentationStyle = .pageSheet
        if let sheet = notifsVC.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        present(notifsVC, animated: true)
    }
    
    @objc private func updateBadge() {
        UNUserNotificationCenter.current().getDeliveredNotifications { [weak self] notifs in
            DispatchQueue.main.async {
                let count = notifs.count
                if count > 0 {
                    self?.headerView.badgeLabel.isHidden = false
                    self?.headerView.badgeLabel.text = "\(count)"
                } else {
                    self?.headerView.badgeLabel.isHidden = true
                }
            }
        }
    }
    
    @objc private func waterTapped() {
        let waterVC = WaterEntryViewController()
        waterVC.onSave = { [weak self] in self?.fetchData() }
        present(waterVC, animated: true)
    }

    
    @objc private func sleepTapped() {
        let sleepVC = SleepEntryViewController()
        sleepVC.onSave = { [weak self] in self?.fetchData() }
        present(sleepVC, animated: true)
    }
    
    private func addHabitTapped() {
        NotificationManager.shared.requestAuthorization { _ in }
        
        let addVC = AddEventViewController()
        if let sheet = addVC.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
        }
        
        addVC.onSave = { [weak self] (name, targetDate, medType, dosage) in
            guard let self = self else { return }
            
            let context = CoreDataManager.shared.viewContext
            let newHabit = HabitLog(context: context)
            let habitId = UUID()
            
            newHabit.id = habitId
            newHabit.name = name
            newHabit.date = targetDate
            newHabit.isDone = false
            
            CoreDataManager.shared.saveContext()
            
            // Schedule Notification 10 minutes prior
            NotificationManager.shared.scheduleMedicineReminder(for: name, at: targetDate, identifier: habitId.uuidString)
            
            // We just need to reload the habits card data
            // But since DailyHabitsCardView loads its own data internally in `loadData()`, we can just call a refresh method if it exists, or just recreate the VC state
            // Let's call a method on habitsCard to reload
            self.habitsCard.reloadHabits()
        }
        
        present(addVC, animated: true)
    }
    
    @objc    
    private func resetTodayData() {
        let context = CoreDataManager.shared.viewContext
        let today = Calendar.current.startOfDay(for: Date())
        
        let reqW: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        reqW.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let water = try? context.fetch(reqW) {
            water.forEach { context.delete($0) }
        }
        
        let reqS: NSFetchRequest<SleepLog> = NSFetchRequest(entityName: "SleepLog")
        reqS.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let sleep = try? context.fetch(reqS) {
            sleep.forEach { context.delete($0) }
        }
        
        let reqM: NSFetchRequest<MoodLog> = NSFetchRequest(entityName: "MoodLog")
        reqM.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let mood = try? context.fetch(reqM) {
            mood.forEach { context.delete($0) }
        }
        
        let reqH: NSFetchRequest<HabitLog> = NSFetchRequest(entityName: "HabitLog")
        reqH.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let habits = try? context.fetch(reqH) {
            habits.forEach { $0.isDone = false }
        }
        
        let reqMed: NSFetchRequest<MedicineLog> = NSFetchRequest(entityName: "MedicineLog")
        if let meds = try? context.fetch(reqMed) {
            meds.forEach { $0.isTaken = false }
        }
        
        CoreDataManager.shared.saveContext()
    }

    @objc private func fetchData() {
        dailyProgressCard.reloadData()
        
        let context = CoreDataManager.shared.viewContext
        var waterTotal: Double = 0
        var sleepTotal: Double = 0
        
        let today = Calendar.current.startOfDay(for: Date())
        
        let waterReq: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        waterReq.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let waterLogs = try? context.fetch(waterReq) {
            waterTotal = waterLogs.reduce(0) { $0 + $1.amountInOunces }
        }
        
        let sleepReq: NSFetchRequest<SleepLog> = NSFetchRequest(entityName: "SleepLog")
        sleepReq.predicate = NSPredicate(format: "date >= %@", today as NSDate)
        if let sleepLogs = try? context.fetch(sleepReq) {
            sleepTotal = sleepLogs.reduce(0) { $0 + $1.hours }
        }
        
        // Fetch weekly sleep data (Current week: Monday to Sunday)
        var weeklySleep: [Double] = [0, 0, 0, 0, 0, 0, 0]
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // Monday
        
        if let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) {
            for i in 0..<7 {
                if let targetDate = calendar.date(byAdding: .day, value: i, to: startOfWeek),
                   let nextDay = calendar.date(byAdding: .day, value: 1, to: targetDate) {
                    let dailyReq: NSFetchRequest<SleepLog> = NSFetchRequest(entityName: "SleepLog")
                    dailyReq.predicate = NSPredicate(format: "date >= %@ AND date < %@", targetDate as NSDate, nextDay as NSDate)
                    if let logs = try? context.fetch(dailyReq) {
                        weeklySleep[i] = logs.reduce(0) { $0 + $1.hours }
                    }
                }
            }
        }
        
        let waterGoal: Double = 3000.0 // ml
        let sleepGoal: Double = 8.0 // hours
        
        DispatchQueue.main.async {
            // Update Water Card
            let waterGlasses = Int(round(waterTotal / 375.0)) // 1 glass = 375ml (3000 / 8)
            let waterGlassesTarget = 8
            self.waterCard.configure(glasses: waterGlasses, total: waterGlassesTarget)
            
            // Update Sleep Card
            self.sleepCard.configure(hours: Float(sleepTotal), target: Float(sleepGoal), weeklyData: weeklySleep)
            
            // Update Medicine Card
            self.medicineCard.reloadMedicines()
            
            // Update Habits Card
            self.habitsCard.reloadHabits()
            
            // Trigger confetti if goals hit (mock logic for now)
            if waterTotal >= waterGoal || sleepTotal >= sleepGoal {
                // self.confettiView.fire()
            }
        }
    }
}
