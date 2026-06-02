//
//  AddEventViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class AddEventViewController: UIViewController {
    
    // (name, date, medType, dosage)
    var onSave: ((String, Date, String?, String?) -> Void)?
    var editingMedicine: MedicineLog?
    
    private let titleLabel = UILabel()
    private let nameField = UITextField()
    
    // Medication Fields
    private let typeLabel = UILabel()
    private let typeSegment = UISegmentedControl(items: ["Capsule", "Tablet", "Syrup", "Powder", "Drops"])
    
    private let dosageLabel = UILabel()
    private let dosageField = UITextField()
    
    private let datePicker = UIDatePicker()
    private let saveButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        
        if let editingMedicine = editingMedicine {
            titleLabel.text = "Edit Reminder"
            nameField.text = editingMedicine.name
            if let date = editingMedicine.targetDate {
                datePicker.date = date
            }
            if let type = editingMedicine.medType, let index = typeToSegmentIndex(type) {
                typeSegment.selectedSegmentIndex = index
            }
            dosageField.text = editingMedicine.dosage
            
            saveButton.setTitle("Save Changes", for: .normal)
        }
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.15, green: 0.15, blue: 0.25, alpha: 1.0)
        
        // Grabber for bottom sheet
        let grabber = UIView()
        grabber.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        grabber.layer.cornerRadius = 2.5
        grabber.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(grabber)
        
        titleLabel.text = "Add Reminder"
        titleLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // Name Field
        nameField.placeholder = "e.g. Vitamin D or Read Book"
        nameField.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        nameField.textColor = .white
        nameField.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        nameField.layer.cornerRadius = 12
        nameField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 54))
        nameField.leftViewMode = .always
        nameField.attributedPlaceholder = NSAttributedString(string: "e.g. Vitamin D", attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.4)])
        nameField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nameField)
        
        // Medication Type
        typeLabel.text = "Type (Optional):"
        typeLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        typeLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        typeLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(typeLabel)
        
        typeSegment.selectedSegmentTintColor = .systemPink
        typeSegment.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        typeSegment.setTitleTextAttributes([.foregroundColor: UIColor.white.withAlphaComponent(0.6)], for: .normal)
        typeSegment.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        typeSegment.translatesAutoresizingMaskIntoConstraints = false
        typeSegment.addTarget(self, action: #selector(typeChanged), for: .valueChanged)
        view.addSubview(typeSegment)
        
        // Dosage
        dosageLabel.text = "Dosage:"
        dosageLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        dosageLabel.textColor = UIColor.white.withAlphaComponent(0.7)
        dosageLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dosageLabel)
        
        dosageField.placeholder = "e.g. 2"
        dosageField.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        dosageField.textColor = .white
        dosageField.keyboardType = .numbersAndPunctuation
        dosageField.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        dosageField.layer.cornerRadius = 12
        dosageField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 54))
        dosageField.leftViewMode = .always
        dosageField.attributedPlaceholder = NSAttributedString(string: "e.g. 2", attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.4)])
        dosageField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dosageField)
        
        // Date Picker
        let timeLabel = UILabel()
        timeLabel.text = "Date & Time:"
        timeLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        timeLabel.textColor = .white
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(timeLabel)
        
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .compact
        datePicker.minimumDate = Date()
        datePicker.tintColor = .systemPink
        datePicker.overrideUserInterfaceStyle = .dark
        datePicker.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(datePicker)
        
        // Save Button
        saveButton.setTitle("Save Reminder", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.backgroundColor = .systemPink
        saveButton.layer.cornerRadius = 16
        saveButton.layer.shadowColor = UIColor.systemPink.cgColor
        saveButton.layer.shadowOpacity = 0.5
        saveButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        saveButton.layer.shadowRadius = 8
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        view.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            grabber.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            grabber.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            grabber.widthAnchor.constraint(equalToConstant: 40),
            grabber.heightAnchor.constraint(equalToConstant: 5),
            
            titleLabel.topAnchor.constraint(equalTo: grabber.bottomAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            nameField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 24),
            nameField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            nameField.heightAnchor.constraint(equalToConstant: 54),
            
            typeLabel.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 20),
            typeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            
            typeSegment.topAnchor.constraint(equalTo: typeLabel.bottomAnchor, constant: 8),
            typeSegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            typeSegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            typeSegment.heightAnchor.constraint(equalToConstant: 40),
            
            dosageLabel.topAnchor.constraint(equalTo: typeSegment.bottomAnchor, constant: 20),
            dosageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            
            dosageField.topAnchor.constraint(equalTo: dosageLabel.bottomAnchor, constant: 8),
            dosageField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            dosageField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            dosageField.heightAnchor.constraint(equalToConstant: 54),
            
            timeLabel.topAnchor.constraint(equalTo: dosageField.bottomAnchor, constant: 32),
            timeLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            
            datePicker.centerYAnchor.constraint(equalTo: timeLabel.centerYAnchor),
            datePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            saveButton.topAnchor.constraint(equalTo: datePicker.bottomAnchor, constant: 40),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            saveButton.heightAnchor.constraint(equalToConstant: 54)
        ])
    }
    
    @objc private func typeChanged() {
        let placeholders = ["e.g. 2", "e.g. 1", "e.g. 15 ml", "e.g. 1 scoop", "e.g. 5 drops"]
        let idx = typeSegment.selectedSegmentIndex
        if placeholders.indices.contains(idx) {
            dosageField.attributedPlaceholder = NSAttributedString(string: placeholders[idx], attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.4)])
        }
    }
    
    @objc private func saveTapped() {
        guard let name = nameField.text, !name.isEmpty else {
            let animation = CABasicAnimation(keyPath: "position")
            animation.duration = 0.1
            animation.repeatCount = 3
            animation.autoreverses = true
            animation.fromValue = NSValue(cgPoint: CGPoint(x: nameField.center.x - 10, y: nameField.center.y))
            animation.toValue = NSValue(cgPoint: CGPoint(x: nameField.center.x + 10, y: nameField.center.y))
            nameField.layer.add(animation, forKey: "position")
            return
        }
        
        let targetDate = datePicker.date
        if targetDate < Date() {
            let alert = UIAlertController(title: "Invalid Date", message: "Reminders must be set for a future date.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true)
            return
        }
        
        let idx = typeSegment.selectedSegmentIndex
        let types = ["Capsule", "Tablet", "Syrup", "Powder", "Drops"]
        let medType = idx >= 0 ? types[idx] : nil
        
        let dosage = dosageField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        
        onSave?(name, targetDate, medType, dosage)
        dismiss(animated: true)
    }
    
    private func typeToSegmentIndex(_ type: String) -> Int? {
        let types = ["Capsule", "Tablet", "Syrup", "Powder", "Drops"]
        return types.firstIndex(where: { $0.lowercased() == type.lowercased() })
    }
}
