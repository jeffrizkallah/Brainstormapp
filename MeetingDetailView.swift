//
//  MeetingDetailView.swift
//  BrainstormApp
//
//  Detailed view of meeting with summary and action items
//

import SwiftUI
import CoreData

struct MeetingDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var meeting: Meeting
    
    @State private var showingTranscript = false
    @State private var showingEditNotes = false
    @State private var editingNotes = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 12) {
                        Text(meeting.title ?? "Untitled Meeting")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .font(.caption)
                                Text(meeting.createdAt ?? Date(), style: .date)
                                    .font(.subheadline)
                            }
                            
                            HStack(spacing: 4) {
                                Image(systemName: "clock")
                                    .font(.caption)
                                Text(meeting.formattedDuration)
                                    .font(.subheadline)
                            }
                        }
                        .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    // Participants
                    if !meeting.participantsArray.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Participants", systemImage: "person.2.fill")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(meeting.participantsArray, id: \.self) { participant in
                                        ParticipantBadge(name: participant)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Summary
                    if let summary = meeting.summary, !summary.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Summary", systemImage: "doc.text.fill")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(summary)
                                .font(.body)
                                .lineSpacing(4)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.purple.opacity(0.08))
                        )
                        .padding(.horizontal)
                    }
                    
                    // Notes Section (User's Personal Notes)
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("My Notes", systemImage: "note.text")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Button(action: {
                                editingNotes = meeting.notes ?? ""
                                showingEditNotes.toggle()
                            }) {
                                Image(systemName: meeting.notes?.isEmpty ?? true ? "plus.circle.fill" : "pencil")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                        
                        if let notes = meeting.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.body)
                                .lineSpacing(4)
                                .foregroundColor(.primary)
                        } else {
                            Text("Add your own reflections and notes here...")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.green.opacity(0.08))
                    )
                    .padding(.horizontal)
                    
                    // Key Points
                    if !meeting.keyPointsArray.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Key Points", systemImage: "star.fill")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            ForEach(meeting.keyPointsArray, id: \.id) { keyPoint in
                                KeyPointRow(keyPoint: keyPoint)
                            }
                        }
                    }
                    
                    // Action Items
                    if !meeting.actionItemsArray.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Action Items", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                                .foregroundColor(.secondary)
                                .padding(.horizontal)
                            
                            ForEach(meeting.actionItemsArray, id: \.id) { actionItem in
                                MeetingActionItemRow(actionItem: actionItem)
                            }
                        }
                    }
                    
                    // Transcript Toggle
                    if let transcript = meeting.transcript, !transcript.isEmpty {
                        Button(action: { showingTranscript.toggle() }) {
                            HStack {
                                Label("View Transcript", systemImage: "text.quote")
                                    .font(.headline)
                                Spacer()
                                Image(systemName: showingTranscript ? "chevron.up" : "chevron.down")
                            }
                            .foregroundColor(.purple)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.purple.opacity(0.1))
                            )
                        }
                        .padding(.horizontal)
                        
                        if showingTranscript {
                            Text(transcript)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(.systemGray6))
                                )
                                .padding(.horizontal)
                                .transition(.opacity.combined(with: .move(edge: .top)))
                        }
                    }
                    
                    // Share Button
                    Button(action: shareMeeting) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share Meeting Summary")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.purple, .purple.opacity(0.8)]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: shareMeeting) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: deleteMeeting) {
                            Label("Delete Meeting", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingEditNotes) {
                EditTextSheet(
                    title: "My Notes",
                    text: $editingNotes,
                    isMultiline: true,
                    placeholder: "Add your reflections, insights, or follow-up items...",
                    onSave: {
                        meeting.notes = editingNotes
                        try? viewContext.save()
                    }
                )
            }
        }
    }
    
    // MARK: - Actions
    
    private func shareMeeting() {
        let keyPoints = meeting.keyPointsArray.map { "• \($0.text ?? "")" }.joined(separator: "\n")
        let actionItems = meeting.actionItemsArray.map { 
            var text = "• \($0.text ?? "")"
            if let assignedTo = $0.assignedTo {
                text += " (@\(assignedTo))"
            }
            return text
        }.joined(separator: "\n")
        
        let text = """
        🎙️ \(meeting.title ?? "Meeting")
        Duration: \(meeting.formattedDuration)
        Date: \(meeting.createdAt?.formatted(date: .abbreviated, time: .shortened) ?? "")
        
        Summary:
        \(meeting.summary ?? "")
        
        Key Points:
        \(keyPoints)
        
        Action Items:
        \(actionItems)
        
        Created with BrainstormApp
        """
        
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
    
    private func deleteMeeting() {
        viewContext.delete(meeting)
        try? viewContext.save()
        dismiss()
    }
}

// MARK: - Participant Badge

struct ParticipantBadge: View {
    let name: String
    
    var initials: String {
        let components = name.components(separatedBy: " ")
        let firstInitial = components.first?.first.map(String.init) ?? ""
        let lastInitial = components.count > 1 ? components.last?.first.map(String.init) ?? "" : ""
        return firstInitial + lastInitial
    }
    
    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.purple.opacity(0.2))
                .frame(width: 32, height: 32)
                .overlay(
                    Text(initials)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.purple)
                )
            
            Text(name)
                .font(.subheadline)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(Color(.systemGray6))
        )
    }
}

// MARK: - Key Point Row

struct KeyPointRow: View {
    let keyPoint: MeetingKeyPoint
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "star.fill")
                .font(.caption)
                .foregroundColor(.yellow)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(keyPoint.text ?? "")
                    .font(.body)
                
                if let timestamp = keyPoint.timestamp, !timestamp.isEmpty {
                    Text(timestamp)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal)
    }
}

// MARK: - Meeting Action Item Row

struct MeetingActionItemRow: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var actionItem: MeetingActionItem
    
    var dueDateColor: Color {
        guard let dueDate = actionItem.dueDate else { return .secondary }
        let now = Date()
        
        if actionItem.isCompleted {
            return .green
        } else if dueDate < now {
            return .red
        } else if dueDate.timeIntervalSince(now) < 86400 * 3 {
            return .orange
        } else {
            return .blue
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: toggleCompleted) {
                ZStack {
                    Circle()
                        .stroke(actionItem.isCompleted ? Color.green : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    
                    if actionItem.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(actionItem.text ?? "")
                    .font(.body)
                    .strikethrough(actionItem.isCompleted, color: .gray)
                    .foregroundColor(actionItem.isCompleted ? .secondary : .primary)
                
                HStack(spacing: 12) {
                    if let assignedTo = actionItem.assignedTo {
                        HStack(spacing: 4) {
                            Image(systemName: "person.fill")
                                .font(.caption2)
                            Text(assignedTo)
                                .font(.caption)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.purple.opacity(0.15))
                        )
                        .foregroundColor(.purple)
                    }
                    
                    if let dueDate = actionItem.dueDate {
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.caption2)
                            Text(dueDate, style: .date)
                                .font(.caption)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(dueDateColor.opacity(0.15))
                        )
                        .foregroundColor(dueDateColor)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal)
    }
    
    private func toggleCompleted() {
        withAnimation(.spring()) {
            actionItem.isCompleted.toggle()
            try? viewContext.save()
        }
    }
}
