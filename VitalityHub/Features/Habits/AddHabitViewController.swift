//
//  AddHabitViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class AddHabitViewController: UIViewController {
    
    var onSave: (() -> Void)?
    
    private let titleLabel = UILabel()
    private let templatesTitle = UILabel()
    
    // Predefined templates
    private let templateStack = UIStackView()
    private let templates = [
        ("Stretch", "🧘‍♂️"),
        ("Yoga", "🧘‍♀️"),
        ("Exercise", "🏋️‍♂️"),
        ("Reading", "📚"),
        ("Meditation", "🧘‍♂️")
    ]
    
    private let customTitle = UILabel()
    private let nameField = UITextField()
    private let emojiField = UITextField()
    
    private let frequencyTitle = UILabel()
    private let frequencySegment = UISegmentedControl(items: ["Daily", "Specific Days"])
    private let daysStack = UIStackView()
    private var dayButtons: [UIButton] = []
    
    private let saveButton = GradientButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        let closeBtn = UIButton(type: .system)
        closeBtn.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeBtn.tintColor = .systemGray
        closeBtn.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        closeBtn.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(closeBtn)
        
        titleLabel.text = "New Habit"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        templatesTitle.text = "Quick Templates"
        templatesTitle.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        templatesTitle.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(templatesTitle)
        
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        templateStack.axis = .horizontal
        templateStack.spacing = 12
        templateStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(templateStack)
        
        for template in templates {
            let btn = createTemplateButton(name: template.0, emoji: template.1)
            templateStack.addArrangedSubview(btn)
        }
        
        customTitle.text = "Custom Habit"
        customTitle.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        customTitle.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(customTitle)
        
        emojiField.placeholder = "😀"
        emojiField.borderStyle = .roundedRect
        emojiField.font = UIFont.systemFont(ofSize: 24)
        emojiField.textAlignment = .center
        emojiField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emojiField)
        
        nameField.placeholder = "Habit Name"
        nameField.borderStyle = .roundedRect
        nameField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nameField)
        
        frequencyTitle.text = "Frequency"
        frequencyTitle.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        frequencyTitle.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(frequencyTitle)
        
        frequencySegment.selectedSegmentIndex = 0
        frequencySegment.addTarget(self, action: #selector(frequencyChanged), for: .valueChanged)
        frequencySegment.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(frequencySegment)
        
        daysStack.axis = .horizontal
        daysStack.spacing = 8
        daysStack.distribution = .equalSpacing
        daysStack.isHidden = true
        daysStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(daysStack)
        
        let days = ["S", "M", "T", "W", "T", "F", "S"]
        for (i, day) in days.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(day, for: .normal)
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
            btn.backgroundColor = UIColor.systemGray6
            btn.tintColor = .systemGray
            btn.layer.cornerRadius = 20
            btn.tag = i + 1 // 1 (Sun) to 7 (Sat) to match Calendar.current.component(.weekday)
            btn.addTarget(self, action: #selector(dayTapped(_:)), for: .touchUpInside)
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.widthAnchor.constraint(equalToConstant: 40).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 40).isActive = true
            dayButtons.append(btn)
            daysStack.addArrangedSubview(btn)
        }
        
        saveButton.setTitle("Save Habit", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        saveButton.layer.cornerRadius = 16
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            closeBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            closeBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            closeBtn.widthAnchor.constraint(equalToConstant: 30),
            closeBtn.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            templatesTitle.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 32),
            templatesTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            scrollView.topAnchor.constraint(equalTo: templatesTitle.bottomAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.heightAnchor.constraint(equalToConstant: 100),
            
            templateStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            templateStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            templateStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            templateStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            
            customTitle.topAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: 24),
            customTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            emojiField.topAnchor.constraint(equalTo: customTitle.bottomAnchor, constant: 12),
            emojiField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            emojiField.widthAnchor.constraint(equalToConstant: 60),
            emojiField.heightAnchor.constraint(equalToConstant: 50),
            
            nameField.centerYAnchor.constraint(equalTo: emojiField.centerYAnchor),
            nameField.leadingAnchor.constraint(equalTo: emojiField.trailingAnchor, constant: 12),
            nameField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            nameField.heightAnchor.constraint(equalToConstant: 50),
            
            frequencyTitle.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 32),
            frequencyTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            frequencySegment.topAnchor.constraint(equalTo: frequencyTitle.bottomAnchor, constant: 12),
            frequencySegment.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            frequencySegment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            daysStack.topAnchor.constraint(equalTo: frequencySegment.bottomAnchor, constant: 20),
            daysStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            daysStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            saveButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            saveButton.heightAnchor.constraint(equalToConstant: 56)
        ])
    }
    
    private func createTemplateButton(name: String, emoji: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.systemGray6
        btn.layer.cornerRadius = 16
        btn.translatesAutoresizingMaskIntoConstraints = false
        
        let emojiLabel = UILabel()
        emojiLabel.text = emoji
        emojiLabel.font = UIFont.systemFont(ofSize: 32)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        btn.addSubview(emojiLabel)
        
        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        nameLabel.textColor = .label
        nameLabel.textAlignment = .center
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        btn.addSubview(nameLabel)
        
        NSLayoutConstraint.activate([
            emojiLabel.centerXAnchor.constraint(equalTo: btn.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: btn.centerYAnchor, constant: -10),
            
            nameLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: btn.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: btn.trailingAnchor, constant: -4)
        ])
        
        // We will store the name and emoji in accessibility properties as a hack to retrieve them
        btn.accessibilityIdentifier = name
        btn.accessibilityValue = emoji
        btn.addTarget(self, action: #selector(templateTapped(_:)), for: .touchUpInside)
        
        container.addSubview(btn)
        NSLayoutConstraint.activate([
            btn.topAnchor.constraint(equalTo: container.topAnchor),
            btn.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            btn.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            btn.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            container.widthAnchor.constraint(equalToConstant: 80),
            container.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        return container
    }
    
    @objc private func templateTapped(_ sender: UIButton) {
        if let name = sender.accessibilityIdentifier, let emoji = sender.accessibilityValue {
            nameField.text = name
            emojiField.text = emoji
            
            // Pop animation
            sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
                sender.transform = .identity
            })
        }
    }
    
    @objc private func frequencyChanged() {
        UIView.animate(withDuration: 0.3) {
            self.daysStack.isHidden = self.frequencySegment.selectedSegmentIndex == 0
        }
    }
    
    @objc private func dayTapped(_ sender: UIButton) {
        let isSelected = sender.backgroundColor == UIColor.systemBlue
        
        if isSelected {
            sender.backgroundColor = UIColor.systemGray6
            sender.tintColor = .systemGray
        } else {
            sender.backgroundColor = UIColor.systemBlue
            sender.tintColor = .white
        }
        
        sender.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, animations: {
            sender.transform = .identity
        })
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func saveTapped() {
        guard let name = nameField.text, !name.isEmpty else {
            shakeView(nameField)
            return
        }
        
        let emoji = emojiField.text?.isEmpty == false ? emojiField.text! : "✨"
        let isDaily = frequencySegment.selectedSegmentIndex == 0
        
        var activeDaysStr = ""
        if !isDaily {
            let selectedDays = dayButtons.filter { $0.backgroundColor == UIColor.systemBlue }.map { String($0.tag) }
            if selectedDays.isEmpty {
                shakeView(daysStack)
                return
            }
            activeDaysStr = selectedDays.joined(separator: ",")
        }
        
        // Save to CoreData
        let context = CoreDataManager.shared.viewContext
        let habit = Habit(context: context)
        habit.id = UUID()
        habit.name = name
        habit.emoji = emoji
        habit.isDaily = isDaily
        habit.activeDays = activeDaysStr
        habit.createdAt = Date()
        
        CoreDataManager.shared.saveContext()
        
        onSave?()
        dismiss(animated: true, completion: nil)
    }
    
    private func shakeView(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
        animation.duration = 0.6
        animation.values = [-10.0, 10.0, -10.0, 10.0, -5.0, 5.0, -2.5, 2.5, 0.0]
        view.layer.add(animation, forKey: "shake")
    }
}
