//
//  ProfileViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit

class ProfileViewController: UIViewController {

    let backgroundView = GradientBackgroundView()
    let nameTextField = UITextField()
    let saveButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    private func setupUI() {
        // Background
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        
        let titleLabel = UILabel()
        titleLabel.text = "Profile Settings"
        titleLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        // Name Field Container
        let container = UIView()
        container.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        container.layer.cornerRadius = 16
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        
        let nameTitle = UILabel()
        nameTitle.text = "YOUR NAME"
        nameTitle.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        nameTitle.textColor = .lightText
        nameTitle.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(nameTitle)
        
        nameTextField.placeholder = "Enter your name"
        nameTextField.text = UserDefaults.standard.string(forKey: "UserName")
        nameTextField.textColor = .white
        nameTextField.font = UIFont.systemFont(ofSize: 18)
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(nameTextField)
        
        saveButton.setTitle("Save Profile", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        saveButton.backgroundColor = UIColor(red: 0.5, green: 0.3, blue: 1.0, alpha: 1.0)
        saveButton.tintColor = .white
        saveButton.layer.cornerRadius = 25
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        view.addSubview(saveButton)
        
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            container.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            container.heightAnchor.constraint(equalToConstant: 80),
            
            nameTitle.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            nameTitle.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            
            nameTextField.topAnchor.constraint(equalTo: nameTitle.bottomAnchor, constant: 8),
            nameTextField.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            
            saveButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -100),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            saveButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func saveTapped() {
        if let name = nameTextField.text, !name.isEmpty {
            UserDefaults.standard.set(name, forKey: "UserName")
            
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
            
            // Show alert
            let alert = UIAlertController(title: "Saved!", message: "Your profile has been updated.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
        }
    }
}
