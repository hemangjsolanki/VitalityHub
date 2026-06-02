//
//  NotificationsViewController.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import UIKit
import UserNotifications

class NotificationsViewController: UIViewController {
    
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let tableView = UITableView()
    
    private var notifications: [UNNotification] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        resetBadgeCount()
        loadNotifications()
    }
    
    private func setupUI() {
        view.backgroundColor = UIColor(red: 0.16, green: 0.11, blue: 0.35, alpha: 1.0)
        
        titleLabel.text = "Notifications"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        closeButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        closeButton.tintColor = UIColor.white.withAlphaComponent(0.6)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(closeButton)
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.white.withAlphaComponent(0.1)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            
            closeButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            closeButton.widthAnchor.constraint(equalToConstant: 30),
            closeButton.heightAnchor.constraint(equalToConstant: 30),
            
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func resetBadgeCount() {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            NotificationCenter.default.post(name: NSNotification.Name("BadgeCountReset"), object: nil)
        }
    }
    
    private func loadNotifications() {
        UNUserNotificationCenter.current().getDeliveredNotifications { [weak self] notifs in
            DispatchQueue.main.async {
                self?.notifications = notifs.sorted(by: { $0.date > $1.date })
                self?.tableView.reloadData()
            }
        }
    }
    
    @objc private func closeTapped() {
        dismiss(animated: true)
    }
}

extension NotificationsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return max(notifications.count, 1)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.backgroundColor = .clear
        
        var content = cell.defaultContentConfiguration()
        
        if notifications.isEmpty {
            content.text = "No recent notifications"
            content.textProperties.color = UIColor.white.withAlphaComponent(0.5)
            content.textProperties.alignment = .center
        } else {
            let notif = notifications[indexPath.row]
            content.text = notif.request.content.title
            content.textProperties.color = .white
            content.textProperties.font = UIFont.systemFont(ofSize: 16, weight: .bold)
            
            content.secondaryText = notif.request.content.body
            content.secondaryTextProperties.color = UIColor.white.withAlphaComponent(0.7)
            
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            formatter.dateStyle = .none
            let timeString = formatter.string(from: notif.date)
            
            let timeLabel = UILabel()
            timeLabel.text = timeString
            timeLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
            timeLabel.textColor = UIColor.white.withAlphaComponent(0.5)
            timeLabel.sizeToFit()
            
            cell.accessoryView = timeLabel
        }
        
        cell.contentConfiguration = content
        cell.selectionStyle = .none
        return cell
    }
}
