//
//  CoreDataManager.swift
//  VitalityHub
//
//  Created by Hemang J. Solanki on 2026-06-02.
//

import CoreData
import Foundation

class CoreDataManager {
    
    static let shared = CoreDataManager()
    
    lazy var persistentContainer: NSPersistentContainer = {
        let model = CoreDataManager.createManagedObjectModel()
        let container = NSPersistentContainer(name: "VitalityHub", managedObjectModel: model)
        
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    private init() {}
    
    func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: NSNotification.Name("CoreDataDidUpdate"), object: nil)
                }
            } catch {
                let nserror = error as NSError
                print("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    // Programmatically define the Core Data model to avoid XML model issues
    static func createManagedObjectModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        
        // --- WaterLog Entity ---
        let waterLogEntity = NSEntityDescription()
        waterLogEntity.name = "WaterLog"
        waterLogEntity.managedObjectClassName = NSStringFromClass(WaterLog.self)
        
        let idAttr = NSAttributeDescription()
        idAttr.name = "id"
        idAttr.attributeType = .UUIDAttributeType
        idAttr.isOptional = false
        
        let amountAttr = NSAttributeDescription()
        amountAttr.name = "amountInOunces"
        amountAttr.attributeType = .doubleAttributeType
        amountAttr.isOptional = false
        
        let dateAttr = NSAttributeDescription()
        dateAttr.name = "date"
        dateAttr.attributeType = .dateAttributeType
        dateAttr.isOptional = false
        
        waterLogEntity.properties = [idAttr, amountAttr, dateAttr]
        
        // --- SleepLog Entity ---
        let sleepLogEntity = NSEntityDescription()
        sleepLogEntity.name = "SleepLog"
        sleepLogEntity.managedObjectClassName = NSStringFromClass(SleepLog.self)
        
        let sleepIdAttr = NSAttributeDescription()
        sleepIdAttr.name = "id"
        sleepIdAttr.attributeType = .UUIDAttributeType
        sleepIdAttr.isOptional = false
        
        let hoursAttr = NSAttributeDescription()
        hoursAttr.name = "hours"
        hoursAttr.attributeType = .doubleAttributeType
        hoursAttr.isOptional = false
        
        let sleepDateAttr = NSAttributeDescription()
        sleepDateAttr.name = "date"
        sleepDateAttr.attributeType = .dateAttributeType
        sleepDateAttr.isOptional = false
        
        sleepLogEntity.properties = [sleepIdAttr, hoursAttr, sleepDateAttr]
        
        // --- MoodLog Entity ---
        let moodLogEntity = NSEntityDescription()
        moodLogEntity.name = "MoodLog"
        moodLogEntity.managedObjectClassName = NSStringFromClass(MoodLog.self)
        
        let moodIdAttr = NSAttributeDescription()
        moodIdAttr.name = "id"
        moodIdAttr.attributeType = .UUIDAttributeType
        moodIdAttr.isOptional = false
        
        let moodIndexAttr = NSAttributeDescription()
        moodIndexAttr.name = "moodIndex"
        moodIndexAttr.attributeType = .integer16AttributeType
        moodIndexAttr.isOptional = false
        
        let moodDateAttr = NSAttributeDescription()
        moodDateAttr.name = "date"
        moodDateAttr.attributeType = .dateAttributeType
        moodDateAttr.isOptional = false
        
        moodLogEntity.properties = [moodIdAttr, moodIndexAttr, moodDateAttr]
        
        // --- Habit Entity (The Schedule) ---
        let habitEntity = NSEntityDescription()
        habitEntity.name = "Habit"
        habitEntity.managedObjectClassName = NSStringFromClass(Habit.self)
        
        let hIdAttr = NSAttributeDescription()
        hIdAttr.name = "id"
        hIdAttr.attributeType = .UUIDAttributeType
        hIdAttr.isOptional = false
        
        let hNameAttr = NSAttributeDescription()
        hNameAttr.name = "name"
        hNameAttr.attributeType = .stringAttributeType
        hNameAttr.isOptional = false
        
        let hEmojiAttr = NSAttributeDescription()
        hEmojiAttr.name = "emoji"
        hEmojiAttr.attributeType = .stringAttributeType
        hEmojiAttr.isOptional = false
        
        let hIsDailyAttr = NSAttributeDescription()
        hIsDailyAttr.name = "isDaily"
        hIsDailyAttr.attributeType = .booleanAttributeType
        hIsDailyAttr.isOptional = false
        
        let hActiveDaysAttr = NSAttributeDescription()
        hActiveDaysAttr.name = "activeDays"
        hActiveDaysAttr.attributeType = .stringAttributeType
        hActiveDaysAttr.isOptional = true
        
        let hCreatedAtAttr = NSAttributeDescription()
        hCreatedAtAttr.name = "createdAt"
        hCreatedAtAttr.attributeType = .dateAttributeType
        hCreatedAtAttr.isOptional = false
        
        habitEntity.properties = [hIdAttr, hNameAttr, hEmojiAttr, hIsDailyAttr, hActiveDaysAttr, hCreatedAtAttr]
        
        // --- HabitLog Entity ---
        let habitLogEntity = NSEntityDescription()
        habitLogEntity.name = "HabitLog"
        habitLogEntity.managedObjectClassName = NSStringFromClass(HabitLog.self)
        
        let habitIdAttr = NSAttributeDescription()
        habitIdAttr.name = "id"
        habitIdAttr.attributeType = .UUIDAttributeType
        habitIdAttr.isOptional = false
        
        let habitNameAttr = NSAttributeDescription()
        habitNameAttr.name = "name"
        habitNameAttr.attributeType = .stringAttributeType
        habitNameAttr.isOptional = false
        
        let habitDateAttr = NSAttributeDescription()
        habitDateAttr.name = "date"
        habitDateAttr.attributeType = .dateAttributeType
        habitDateAttr.isOptional = false
        
        let habitDoneAttr = NSAttributeDescription()
        habitDoneAttr.name = "isDone"
        habitDoneAttr.attributeType = .booleanAttributeType
        habitDoneAttr.isOptional = false
        
        habitLogEntity.properties = [habitIdAttr, habitNameAttr, habitDateAttr, habitDoneAttr]
        
        // --- MedicineLog Entity ---
        let medicineLogEntity = NSEntityDescription()
        medicineLogEntity.name = "MedicineLog"
        medicineLogEntity.managedObjectClassName = NSStringFromClass(MedicineLog.self)
        
        let medIdAttr = NSAttributeDescription()
        medIdAttr.name = "id"
        medIdAttr.attributeType = .UUIDAttributeType
        medIdAttr.isOptional = false
        
        let medNameAttr = NSAttributeDescription()
        medNameAttr.name = "name"
        medNameAttr.attributeType = .stringAttributeType
        medNameAttr.isOptional = false
        
        let medTimeAttr = NSAttributeDescription()
        medTimeAttr.name = "timeString"
        medTimeAttr.attributeType = .stringAttributeType
        medTimeAttr.isOptional = false
        
        let medTargetDateAttr = NSAttributeDescription()
        medTargetDateAttr.name = "targetDate"
        medTargetDateAttr.attributeType = .dateAttributeType
        medTargetDateAttr.isOptional = true // true to avoid crash on existing data migration
        
        let medDoneAttr = NSAttributeDescription()
        medDoneAttr.name = "isTaken"
        medDoneAttr.attributeType = .booleanAttributeType
        medDoneAttr.isOptional = false
        
        let medTypeAttr = NSAttributeDescription()
        medTypeAttr.name = "medType"
        medTypeAttr.attributeType = .stringAttributeType
        medTypeAttr.isOptional = true // Optional for backward compatibility
        
        let medDosageAttr = NSAttributeDescription()
        medDosageAttr.name = "dosage"
        medDosageAttr.attributeType = .stringAttributeType
        medDosageAttr.isOptional = true // Optional for backward compatibility
        
        medicineLogEntity.properties = [medIdAttr, medNameAttr, medTimeAttr, medTargetDateAttr, medDoneAttr, medTypeAttr, medDosageAttr]
        
        model.entities = [waterLogEntity, sleepLogEntity, moodLogEntity, habitLogEntity, medicineLogEntity, habitEntity]
        return model
    }
}

// Model Subclasses
@objc(WaterLog)
public class WaterLog: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var amountInOunces: Double
    @NSManaged public var date: Date
}

@objc(SleepLog)
public class SleepLog: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var hours: Double
    @NSManaged public var date: Date
}

@objc(MoodLog)
public class MoodLog: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var moodIndex: Int16
    @NSManaged public var date: Date
}

@objc(HabitLog)
public class HabitLog: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var date: Date
    @NSManaged public var isDone: Bool
}

@objc(MedicineLog)
public class MedicineLog: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var timeString: String
    @NSManaged public var targetDate: Date?
    @NSManaged public var isTaken: Bool
    @NSManaged public var medType: String?
    @NSManaged public var dosage: String?
}

@objc(Habit)
public class Habit: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var emoji: String
    @NSManaged public var isDaily: Bool
    @NSManaged public var activeDays: String?
    @NSManaged public var createdAt: Date
}
