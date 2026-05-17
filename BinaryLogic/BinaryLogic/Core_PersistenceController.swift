import CoreData
import Foundation

struct Core_LeaderboardEntry: Identifiable, Equatable {
    let id: NSManagedObjectID
    let playerName: String
    let mode: String
    let operation: String
    let score: Int
    let combo: Int
    let date: Date
}

struct Core_PersistenceController {
    let container: NSPersistentContainer
    private let config: Core_ConfigReader

    init(config: Core_ConfigReader, inMemory: Bool = false) {
        self.config = config
        container = NSPersistentContainer(name: config.string(for: "game.storage.modelName"))
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            container.persistentStoreDescriptions = [description]
        }
        container.loadPersistentStores { _, error in
            if let error = error {
                let wrapped = Core_StorageError.storeLoadFailed(["message": error.localizedDescription])
                NotificationCenter.default.post(name: .gameStorageFailed, object: nil, userInfo: ["error": wrapped])
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func scoreRecorded(playerName: String, mode: Game_Mode, operation: Game_LogicOperation, score: Int, combo: Int) {
        let context = container.newBackgroundContext()
        context.perform {
            let entityName = config.string(for: "game.storage.scoreEntity")
            let record = NSEntityDescription.insertNewObject(forEntityName: entityName, into: context)
            record.setValue(UUID(), forKey: "identifier")
            record.setValue(playerName, forKey: "playerName")
            record.setValue(mode.rawValue, forKey: "mode")
            record.setValue(operation.rawValue, forKey: "operation")
            record.setValue(score, forKey: "score")
            record.setValue(combo, forKey: "combo")
            record.setValue(Date(), forKey: "date")
            do {
                try context.save()
            } catch {
                let wrapped = Core_StorageError.saveFailed(["message": error.localizedDescription, "score": score])
                NotificationCenter.default.post(name: .gameStorageFailed, object: nil, userInfo: ["error": wrapped])
            }
        }
    }

    func leaderboardFetched(mode: Game_Mode?, limit: Int) -> [Core_LeaderboardEntry] {
        let request = NSFetchRequest<NSManagedObject>(entityName: config.string(for: "game.storage.scoreEntity"))
        request.fetchLimit = limit
        request.sortDescriptors = [
            NSSortDescriptor(key: "score", ascending: false),
            NSSortDescriptor(key: "combo", ascending: false),
            NSSortDescriptor(key: "date", ascending: false)
        ]
        if let mode = mode {
            request.predicate = NSPredicate(format: "mode == %@", mode.rawValue)
        }
        do {
            return try container.viewContext.fetch(request).map { object in
                Core_LeaderboardEntry(
                    id: object.objectID,
                    playerName: object.value(forKey: "playerName") as? String ?? config.string(for: "game.player.defaultName"),
                    mode: object.value(forKey: "mode") as? String ?? Game_Mode.classic.rawValue,
                    operation: object.value(forKey: "operation") as? String ?? Game_LogicOperation.and.rawValue,
                    score: object.value(forKey: "score") as? Int ?? Int(),
                    combo: object.value(forKey: "combo") as? Int ?? Int(),
                    date: object.value(forKey: "date") as? Date ?? Date()
                )
            }
        } catch {
            return []
        }
    }
}

extension NSManagedObject {
    var scoreRecordTitle: String {
        let name = value(forKey: "playerName") as? String ?? String()
        let score = value(forKey: "score") as? Int ?? Int()
        return "\(name) · \(score)"
    }
}
