//
//  MeetingDataModel.swift
//  BrainstormApp
//
//  Core Data model extensions for Meetings
//

import Foundation
import CoreData

/*
IMPORTANT: Add this entity to BrainstormModel.xcdatamodeld in Xcode:

Entity: Meeting
Attributes:
- id: UUID
- createdAt: Date
- title: String (optional)
- transcript: String (optional)
- summary: String (optional)
- duration: Double (in seconds)
- participants: String (optional) - comma-separated names
- audioFileName: String (optional)
- notes: String (optional) - User's personal notes

Relationships:
- keyPoints: To-Many relationship to MeetingKeyPoint (inverse: meeting, Delete Rule: Cascade)
- actionItems: To-Many relationship to MeetingActionItem (inverse: meeting, Delete Rule: Cascade)

---

Entity: MeetingKeyPoint
Attributes:
- id: UUID
- text: String (optional)
- order: Int16
- timestamp: String (optional) - time in meeting when mentioned

Relationships:
- meeting: To-One relationship to Meeting (inverse: keyPoints)

---

Entity: MeetingActionItem
Attributes:
- id: UUID
- text: String (optional)
- assignedTo: String (optional)
- isCompleted: Boolean (default: false)
- dueDate: Date (optional)
- order: Int16

Relationships:
- meeting: To-One relationship to Meeting (inverse: actionItems)
*/

// MARK: - Meeting Extension

extension Meeting {
    var keyPointsArray: [MeetingKeyPoint] {
        let set = keyPoints as? Set<MeetingKeyPoint> ?? []
        return set.sorted { $0.order < $1.order }
    }
    
    var actionItemsArray: [MeetingActionItem] {
        let set = actionItems as? Set<MeetingActionItem> ?? []
        return set.sorted { $0.order < $1.order }
    }
    
    var formattedDuration: String {
        let minutes = Int(duration / 60)
        let seconds = Int(duration.truncatingRemainder(dividingBy: 60))
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        } else {
            return "\(seconds)s"
        }
    }
    
    var participantsArray: [String] {
        guard let participants = participants, !participants.isEmpty else { return [] }
        return participants.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }
    
    var completionPercentage: Double {
        let items = actionItemsArray
        guard !items.isEmpty else { return 0 }
        let completed = items.filter { $0.isCompleted }.count
        return Double(completed) / Double(items.count)
    }
}

// MARK: - Meeting Key Point Extension

extension MeetingKeyPoint {
    var displayText: String {
        if let timestamp = timestamp, !timestamp.isEmpty {
            return "[\(timestamp)] \(text ?? "")"
        }
        return text ?? ""
    }
}
