//
//  ScheduleViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import CoreData

class ScheduleViewController: UIViewController {

    let backgroundView = GradientBackgroundView()
    let tableView = UITableView()
    
    private var medicines: [MedicineLog] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleDataUpdate), name: NSNotification.Name("CoreDataDidUpdate"), object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func handleDataUpdate() {
        loadMedicines(animate: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadMedicines(animate: true)
    }

    private func setupUI() {
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        
        let titleLabel = UILabel()
        titleLabel.text = "Today's Schedule"
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        let addButton = UIButton(type: .system)
        addButton.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        addButton.tintColor = .white
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.addTarget(self, action: #selector(addMedicineTapped), for: .touchUpInside)
        view.addSubview(addButton)
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(ScheduleCardCell.self, forCellReuseIdentifier: ScheduleCardCell.identifier)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            addButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.widthAnchor.constraint(equalToConstant: 40),
            addButton.heightAnchor.constraint(equalToConstant: 40),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -100)
        ])
    }
    
    private func loadMedicines(animate: Bool = false) {
        let context = CoreDataManager.shared.viewContext
        let req: NSFetchRequest<MedicineLog> = NSFetchRequest(entityName: "MedicineLog")
        req.sortDescriptors = [NSSortDescriptor(key: "targetDate", ascending: true)]
        
        let today = Calendar.current.startOfDay(for: Date())
        req.predicate = NSPredicate(format: "targetDate >= %@", today as NSDate)
        
        if let results = try? context.fetch(req) {
            self.medicines = results.filter { Calendar.current.isDate($0.targetDate ?? today, inSameDayAs: today) }
        }
        
        if self.medicines.isEmpty {
            let m1 = MedicineLog(context: context)
            m1.id = UUID()
            m1.name = "Vitamin C"
            m1.timeString = "08:00 AM"
            m1.targetDate = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date())
            m1.isTaken = false
            
            let m2 = MedicineLog(context: context)
            m2.id = UUID()
            m2.name = "Omega 3"
            m2.timeString = "12:00 PM"
            m2.targetDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date())
            m2.isTaken = false
            
            CoreDataManager.shared.saveContext()
            self.medicines = [m1, m2]
        }
        
        tableView.reloadData()
        
        if animate {
            animateTableView()
        }
    }
    
    private func animateTableView() {
        tableView.layoutIfNeeded()
        let cells = tableView.visibleCells
        
        for cell in cells {
            cell.transform = CGAffineTransform(translationX: 0, y: tableView.bounds.height)
            cell.alpha = 0
        }
        
        var delayCounter = 0
        for cell in cells {
            UIView.animate(withDuration: 0.6, delay: Double(delayCounter) * 0.1, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseInOut, animations: {
                cell.transform = CGAffineTransform.identity
                cell.alpha = 1
            }, completion: nil)
            delayCounter += 1
        }
    }
    
    @objc private func addMedicineTapped() {
        NotificationManager.shared.requestAuthorization { _ in }
        
        let addVC = AddEventViewController()
        if let sheet = addVC.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
        }
        
        addVC.onSave = { [weak self] (name, targetDate, medType, dosage) in
            guard let self = self else { return }
            
            let context = CoreDataManager.shared.viewContext
            let newMed = MedicineLog(context: context)
            let medId = UUID()
            
            newMed.id = medId
            newMed.name = name
            newMed.targetDate = targetDate
            newMed.timeString = self.formatTime(targetDate)
            newMed.isTaken = false
            newMed.medType = medType
            newMed.dosage = dosage
            
            CoreDataManager.shared.saveContext()
            
            NotificationManager.shared.scheduleMedicineReminder(for: name, at: targetDate, identifier: medId.uuidString)
            
            self.loadMedicines(animate: true)
        }
        
        present(addVC, animated: true)
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func editMedicine(_ med: MedicineLog, at indexPath: IndexPath) {
        let addVC = AddEventViewController()
        
        // Pass existing data
        addVC.editingMedicine = med
        
        if let sheet = addVC.sheetPresentationController {
            sheet.detents = [.medium()]
            sheet.prefersGrabberVisible = true
        }
        
        addVC.onSave = { [weak self] (newName, newDate, newType, newDosage) in
            guard let self = self else { return }
            
            med.name = newName
            med.targetDate = newDate
            med.timeString = self.formatTime(newDate)
            med.medType = newType
            med.dosage = newDosage
            
            CoreDataManager.shared.saveContext()
            
            let idString = med.id.uuidString
            NotificationManager.shared.cancelReminder(identifier: idString)
            if let target = med.targetDate {
                NotificationManager.shared.scheduleMedicineReminder(for: newName, at: target, identifier: idString)
            }
            
            self.loadMedicines()
        }
        
        present(addVC, animated: true)
    }
}

extension ScheduleViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return medicines.count
    }
    
    private func getDose(for med: MedicineLog) -> String? {
        if let dosage = med.dosage, let type = med.medType, !dosage.isEmpty {
            let lowerType = type.lowercased()
            if lowerType == "syrup" {
                return "\(dosage) ml"
            } else if lowerType == "powder" {
                return "\(dosage) scoop\(dosage == "1" ? "" : "s")"
            }
            
            var finalType = lowerType
            if dosage != "1" && !finalType.hasSuffix("s") {
                finalType += "s"
            }
            return "\(dosage) \(finalType)"
        }
        return nil
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ScheduleCardCell.identifier, for: indexPath) as? ScheduleCardCell else {
            return UITableViewCell()
        }
        let med = medicines[indexPath.row]
        let doseText = getDose(for: med)
        cell.configure(time: med.timeString, title: med.name, isTaken: med.isTaken, doseText: doseText)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let med = medicines[indexPath.row]
        med.isTaken.toggle()
        CoreDataManager.shared.saveContext()
        
        // Bounce animation
        if let cell = tableView.cellForRow(at: indexPath) {
            cell.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: [], animations: {
                cell.transform = .identity
            })
        }
        
        tableView.reloadRows(at: [indexPath], with: .fade)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let med = medicines[indexPath.row]
        
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            let idString = med.id.uuidString
            NotificationManager.shared.cancelReminder(identifier: idString)

            
            CoreDataManager.shared.viewContext.delete(med)
            CoreDataManager.shared.saveContext()
            
            self.medicines.remove(at: indexPath.row)
            self.tableView.deleteRows(at: [indexPath], with: .left)
            
            completionHandler(true)
        }
        deleteAction.image = UIImage(systemName: "trash.fill")
        deleteAction.backgroundColor = UIColor.systemRed
        
        var actions: [UIContextualAction] = [deleteAction]
        
        if !med.isTaken {
            let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] (action, view, completionHandler) in
                self?.editMedicine(med, at: indexPath)
                completionHandler(true)
            }
            editAction.image = UIImage(systemName: "pencil")
            editAction.backgroundColor = UIColor.systemBlue
            actions.append(editAction)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: actions)
        configuration.performsFirstActionWithFullSwipe = false
        return configuration
    }
}
