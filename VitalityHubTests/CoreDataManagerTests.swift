import XCTest
import CoreData
@testable import VitalityHub

class CoreDataManagerTests: XCTestCase {
    
    var persistentContainer: NSPersistentContainer!
    
    override func setUp() {
        super.setUp()
        
        let model = CoreDataManager.createManagedObjectModel()
        persistentContainer = NSPersistentContainer(name: "VitalityHub", managedObjectModel: model)
        
        // Use an in-memory store for testing
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        persistentContainer.persistentStoreDescriptions = [description]
        
        persistentContainer.loadPersistentStores { (description, error) in
            XCTAssertNil(error)
        }
    }
    
    override func tearDown() {
        persistentContainer = nil
        super.tearDown()
    }
    
    func testSaveWaterLog() {
        let context = persistentContainer.viewContext
        let waterLog = WaterLog(context: context)
        waterLog.id = UUID()
        waterLog.amountInOunces = 16.0
        waterLog.date = Date()
        
        XCTAssertNoThrow(try context.save(), "Saving WaterLog should not throw an error")
        
        let fetchRequest: NSFetchRequest<WaterLog> = NSFetchRequest(entityName: "WaterLog")
        let results = try? context.fetch(fetchRequest)
        
        XCTAssertEqual(results?.count, 1)
        XCTAssertEqual(results?.first?.amountInOunces, 16.0)
    }
    
    func testSaveSleepLog() {
        let context = persistentContainer.viewContext
        let sleepLog = SleepLog(context: context)
        sleepLog.id = UUID()
        sleepLog.hours = 7.5
        sleepLog.date = Date()
        
        XCTAssertNoThrow(try context.save(), "Saving SleepLog should not throw an error")
        
        let fetchRequest: NSFetchRequest<SleepLog> = NSFetchRequest(entityName: "SleepLog")
        let results = try? context.fetch(fetchRequest)
        
        XCTAssertEqual(results?.count, 1)
        XCTAssertEqual(results?.first?.hours, 7.5)
    }
}
