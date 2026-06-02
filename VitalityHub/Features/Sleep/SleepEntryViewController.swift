//
//  SleepEntryViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class SleepEntryViewController: UIViewController {
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Log Sleep"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let hoursLabel: UILabel = {
        let label = UILabel()
        label.text = "Duration (Hours)"
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let hoursSlider: UISlider = {
        let slider = UISlider()
        slider.minimumValue = 0.0
        slider.maximumValue = 12.0
        slider.value = 8.0
        slider.translatesAutoresizingMaskIntoConstraints = false
        return slider
    }()
    
    private let displayHoursLabel: UILabel = {
        let label = UILabel()
        label.text = "8.0 hours"
        label.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Save", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = .systemIndigo
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    var onSave: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(titleLabel)
        view.addSubview(hoursLabel)
        view.addSubview(hoursSlider)
        view.addSubview(displayHoursLabel)
        view.addSubview(saveButton)
        
        hoursSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            hoursLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 40),
            hoursLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            
            hoursSlider.topAnchor.constraint(equalTo: hoursLabel.bottomAnchor, constant: 16),
            hoursSlider.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            hoursSlider.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            displayHoursLabel.topAnchor.constraint(equalTo: hoursSlider.bottomAnchor, constant: 16),
            displayHoursLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            saveButton.topAnchor.constraint(equalTo: displayHoursLabel.bottomAnchor, constant: 40),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            saveButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func sliderChanged() {
        let roundedValue = round(hoursSlider.value * 10) / 10.0
        displayHoursLabel.text = "\(roundedValue) hours"
    }
    
    @objc private func saveTapped() {
        let roundedValue = Double(round(hoursSlider.value * 10) / 10.0)
        
        guard roundedValue > 0 else {
            shakeView(displayHoursLabel)
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            return
        }
        
        let context = CoreDataManager.shared.viewContext
        let sleepLog = SleepLog(context: context)
        sleepLog.id = UUID()
        sleepLog.hours = roundedValue
        sleepLog.date = Date()
        
        CoreDataManager.shared.saveContext()
        
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        onSave?()
        dismiss(animated: true, completion: nil)
    }
    
    private func shakeView(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
        animation.duration = 0.6
        animation.values = [-20.0, 20.0, -20.0, 20.0, -10.0, 10.0, -5.0, 5.0, 0.0]
        view.layer.add(animation, forKey: "shake")
    }
}
