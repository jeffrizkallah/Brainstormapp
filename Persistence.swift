//
//  Persistence.swift
//  BrainstormApp
//
//  Core Data persistence controller
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "BrainstormModel")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    // Preview helper
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext
        
        // Create sample data
        let sampleIdea = Idea(context: viewContext)
        sampleIdea.id = UUID()
        sampleIdea.createdAt = Date()
        sampleIdea.title = "Launch a Podcast"
        sampleIdea.summary = "Start a weekly podcast about technology and innovation."
        sampleIdea.transcript = "I've been thinking about starting a podcast..."
        
        let step1 = ActionStep(context: viewContext)
        step1.id = UUID()
        step1.text = "Research podcast topics and format"
        step1.isCompleted = false
        step1.order = 0
        step1.dueDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())
        step1.idea = sampleIdea
        
        let step2 = ActionStep(context: viewContext)
        step2.id = UUID()
        step2.text = "Purchase recording equipment"
        step2.isCompleted = false
        step2.order = 1
        step2.dueDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())
        step2.idea = sampleIdea
        
        do {
            try viewContext.save()
        } catch {
            fatalError("Preview data creation failed: \(error)")
        }
        
        return controller
    }()
}
