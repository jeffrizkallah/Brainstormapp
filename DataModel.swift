//
//  BrainstormModel.xcdatamodeld
//  BrainstormApp
//
//  Core Data model definition
//

import Foundation
import CoreData

// This file represents the data model that would be created in Xcode's visual editor
// In a real Xcode project, you would create this using the .xcdatamodeld file

// Note: Since we can't create the actual .xcdatamodeld file programmatically,
// you'll need to create it in Xcode following these specifications:

/*
Entity: Idea
Attributes:
- id: UUID
- createdAt: Date
- transcript: String (optional)
- title: String (optional)
- summary: String (optional)

Relationships:
- steps: To-Many relationship to ActionStep (inverse: idea, Delete Rule: Cascade)

---

Entity: ActionStep
Attributes:
- id: UUID
- text: String (optional)
- isCompleted: Boolean (default: false)
- order: Int16
- dueDate: Date (optional)

Relationships:
- idea: To-One relationship to Idea (inverse: steps)
*/

// MARK: - Idea Extension

extension Idea {
    var stepsArray: [ActionStep] {
        let set = steps as? Set<ActionStep> ?? []
        return set.sorted { $0.order < $1.order }
    }
}
