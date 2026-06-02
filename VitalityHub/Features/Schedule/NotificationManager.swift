//
//  NotificationManager.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func scheduleMedicineReminder(for medicineName: String, at targetDate: Date, identifier: String) {
        let center = UNUserNotificationCenter.current()
        
        // 1. Five Minutes Before Notification
        let advanceDate = targetDate.addingTimeInterval(-300)
        if advanceDate > Date() {
            let advanceContent = UNMutableNotificationContent()
            advanceContent.title = "Medicine Reminder"
            advanceContent.body = "In 5 minutes: Time to take \(medicineName)."
            advanceContent.sound = .default
            advanceContent.badge = NSNumber(value: 1)
            
            let advanceComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: advanceDate)
            let advanceTrigger = UNCalendarNotificationTrigger(dateMatching: advanceComponents, repeats: false)
            let advanceRequest = UNNotificationRequest(identifier: "\(identifier)-5min", content: advanceContent, trigger: advanceTrigger)
            
            center.add(advanceRequest) { error in
                if let error = error {
                    print("Error scheduling 5-min notification: \(error.localizedDescription)")
                }
            }
        }
        
        // 2. Exact Time Notification
        if targetDate > Date() {
            let exactContent = UNMutableNotificationContent()
            exactContent.title = "Time for your Medicine!"
            exactContent.body = "It's time to take \(medicineName)."
            exactContent.sound = .default
            exactContent.badge = NSNumber(value: 1)
            
            let exactComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: targetDate)
            let exactTrigger = UNCalendarNotificationTrigger(dateMatching: exactComponents, repeats: false)
            let exactRequest = UNNotificationRequest(identifier: "\(identifier)-exact", content: exactContent, trigger: exactTrigger)
            
            center.add(exactRequest) { error in
                if let error = error {
                    print("Error scheduling exact notification: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func cancelReminder(identifier: String) {
        let identifiers = [identifier, "\(identifier)-5min", "\(identifier)-exact"]
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    func scheduleDailyWaterReminders() {
        let center = UNUserNotificationCenter.current()
        let messages = [
            "Time to hydrate 💧",
            "Your body will thank you for a glass of water 🌊",
            "Hydration = Energy ⚡️",
            "Stay refreshed, drink some water 💙",
            "Keep your streak alive 🔥",
            "Small sip, big benefits 💧",
            "Water break! 🚰",
            "Don't forget your daily goal 🌟"
        ]
        let hours = [7, 9, 11, 13, 15, 17, 19, 21] // 7 AM to 9 PM, every 2 hours
        
        for (index, hour) in hours.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "Water Reminder"
            content.body = messages[index % messages.count]
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = 0
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "water-reminder-\(hour)", content: content, trigger: trigger)
            
            center.add(request) { error in
                if let error = error {
                    print("Error scheduling water reminder for hour \(hour): \(error.localizedDescription)")
                }
            }
        }
    }
}
