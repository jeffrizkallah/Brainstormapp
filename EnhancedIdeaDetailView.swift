//
//  EnhancedIdeaDetailView.swift
//  BrainstormApp
//
//  Enhanced detailed view with editing, notes, and priority
//

import SwiftUI
import CoreData

struct EnhancedIdeaDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var idea: Idea
    
    @State private var showingEditTitle = false
    @State private var showingEditSummary = false
    @State private var showingEditNotes = false
    @State private var showingAddStep = false
    @State private var editingTitle = ""
    @State private var editingSummary = ""
    @State private var editingNotes = ""
    @State private var newStepText = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Title Section (Editable)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(idea.title ?? "Untitled Idea")
                                .font(.title)
                                .fontWeight(.bold)
                            
                            Spacer()
                            
                            Button(action: { 
                                editingTitle = idea.title ?? ""
                                showingEditTitle.toggle()
                            }) {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        HStack {
                            Image(systemName: "calendar")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(idea.createdAt ?? Date(), style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            ProgressBadge(progress: calculateProgress())
                        }
                    }
                    .padding(.horizontal)
                    
                    // Summary Section (Editable & Expandable)
                    if let summary = idea.summary, !summary.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("Summary", systemImage: "doc.text")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                
                                Spacer()
                                
                                Button(action: {
                                    editingSummary = idea.summary ?? ""
                                    showingEditSummary.toggle()
                                }) {
                                    Image(systemName: "pencil")
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                }
                            }
                            
                            Text(summary)
                                .font(.body)
                                .lineSpacing(4)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.blue.opacity(0.08))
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
                                editingNotes = idea.notes ?? ""
                                showingEditNotes.toggle()
                            }) {
                                Image(systemName: idea.notes?.isEmpty ?? true ? "plus.circle.fill" : "pencil")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        if let notes = idea.notes, !notes.isEmpty {
                            Text(notes)
                                .font(.body)
                                .lineSpacing(4)
                                .foregroundColor(.primary)
                        } else {
                            Text("Add your own notes and thoughts here...")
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
                    
                    // Quick Stats
                    QuickStatsView(idea: idea)
                        .padding(.horizontal)
                    
                    // Action Steps Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Action Steps", systemImage: "checklist")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Button(action: { showingAddStep.toggle() }) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title3)
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.horizontal)
                        
                        ForEach(idea.stepsArray) { step in
                            EnhancedActionStepRow(step: step, onDelete: {
                                deleteStep(step)
                            })
                        }
                    }
                    
                    // Original Transcript (Collapsible)
                    if let transcript = idea.transcript, !transcript.isEmpty {
                        DisclosureGroup {
                            Text(transcript)
                                .font(.body)
                                .foregroundColor(.secondary)
                                .padding()
                        } label: {
                            Label("Original Transcript", systemImage: "waveform")
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.gray.opacity(0.08))
                        )
                        .padding(.horizontal)
                    }
                    
                    // Share Button
                    Button(action: shareIdea) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Share This Idea")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [.blue, .blue.opacity(0.8)]),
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
                        Button(action: shareIdea) {
                            Label("Share", systemImage: "square.and.arrow.up")
                        }
                        
                        Divider()
                        
                        Button(role: .destructive, action: deleteIdea) {
                            Label("Delete Idea", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showingEditTitle) {
                EditTextSheet(
                    title: "Edit Title",
                    text: $editingTitle,
                    onSave: {
                        idea.title = editingTitle
                        try? viewContext.save()
                    }
                )
            }
            .sheet(isPresented: $showingEditSummary) {
                EditTextSheet(
                    title: "Edit Summary",
                    text: $editingSummary,
                    isMultiline: true,
                    onSave: {
                        idea.summary = editingSummary
                        try? viewContext.save()
                    }
                )
            }
            .sheet(isPresented: $showingEditNotes) {
                EditTextSheet(
                    title: "My Notes",
                    text: $editingNotes,
                    isMultiline: true,
                    placeholder: "Add your thoughts, reminders, or additional context...",
                    onSave: {
                        idea.notes = editingNotes
                        try? viewContext.save()
                    }
                )
            }
            .sheet(isPresented: $showingAddStep) {
                AddStepSheet(idea: idea, text: $newStepText)
            }
        }
    }
    
    // MARK: - Helper Functions
    
    private func calculateProgress() -> Double {
        let steps = idea.stepsArray
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count)
    }
    
    private func deleteStep(_ step: ActionStep) {
        withAnimation {
            viewContext.delete(step)
            try? viewContext.save()
        }
    }
    
    private func deleteIdea() {
        viewContext.delete(idea)
        try? viewContext.save()
        dismiss()
    }
    
    private func shareIdea() {
        let steps = idea.stepsArray.map { "• \($0.text ?? "")" }.joined(separator: "\n")
        let text = """
        💡 \(idea.title ?? "My Idea")
        
        \(idea.summary ?? "")
        
        Action Steps:
        \(steps)
        
        Created with BrainstormApp
        """
        
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(activityVC, animated: true)
        }
    }
}

// MARK: - Enhanced Action Step Row

struct EnhancedActionStepRow: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var step: ActionStep
    let onDelete: () -> Void
    
    @State private var showingEditSheet = false
    @State private var editingText = ""
    @State private var showingDatePicker = false
    @State private var editingDate: Date = Date()
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Checkbox with animation
            Button(action: toggleCompleted) {
                ZStack {
                    Circle()
                        .stroke(step.isCompleted ? Color.green : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 28, height: 28)
                    
                    if step.isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.green)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .animation(.spring(), value: step.isCompleted)
            
            // Step Content
            VStack(alignment: .leading, spacing: 8) {
                Text(step.text ?? "")
                    .font(.body)
                    .strikethrough(step.isCompleted, color: .gray)
                    .foregroundColor(step.isCompleted ? .secondary : .primary)
                
                HStack(spacing: 12) {
                    // Due Date
                    if let dueDate = step.dueDate {
                        Button(action: {
                            editingDate = dueDate
                            showingDatePicker.toggle()
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "calendar")
                                    .font(.caption)
                                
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
                    
                    Spacer()
                }
            }
            
            // More Menu
            Menu {
                Button(action: {
                    editingText = step.text ?? ""
                    showingEditSheet.toggle()
                }) {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(action: {
                    editingDate = step.dueDate ?? Date()
                    showingDatePicker.toggle()
                }) {
                    Label("Change Due Date", systemImage: "calendar")
                }
                
                Divider()
                
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .foregroundColor(.secondary)
                    .padding(8)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .padding(.horizontal)
        .sheet(isPresented: $showingEditSheet) {
            EditTextSheet(
                title: "Edit Step",
                text: $editingText,
                onSave: {
                    step.text = editingText
                    try? viewContext.save()
                }
            )
        }
        .sheet(isPresented: $showingDatePicker) {
            DatePickerSheet(
                date: $editingDate,
                onSave: {
                    step.dueDate = editingDate
                    try? viewContext.save()
                }
            )
        }
    }
    
    private var dueDateColor: Color {
        guard let dueDate = step.dueDate else { return .secondary }
        let now = Date()
        
        if step.isCompleted {
            return .green
        } else if dueDate < now {
            return .red
        } else if dueDate.timeIntervalSince(now) < 86400 * 3 { // Within 3 days
            return .orange
        } else {
            return .blue
        }
    }
    
    private func toggleCompleted() {
        withAnimation(.spring()) {
            step.isCompleted.toggle()
            try? viewContext.save()
        }
    }
}

// MARK: - Progress Badge

struct ProgressBadge: View {
    let progress: Double
    
    var color: Color {
        if progress == 1.0 { return .green }
        if progress > 0 { return .blue }
        return .gray
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            
            Text("\(Int(progress * 100))%")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
        )
    }
}

// MARK: - Quick Stats View

struct QuickStatsView: View {
    @ObservedObject var idea: Idea
    
    var body: some View {
        HStack(spacing: 16) {
            StatItem(
                icon: "list.bullet",
                value: "\(idea.stepsArray.count)",
                label: "Steps"
            )
            
            StatItem(
                icon: "checkmark.circle.fill",
                value: "\(idea.stepsArray.filter { $0.isCompleted }.count)",
                label: "Done",
                color: .green
            )
            
            StatItem(
                icon: "clock",
                value: "\(idea.stepsArray.filter { !$0.isCompleted }.count)",
                label: "Remaining",
                color: .orange
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
        )
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = .blue
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Edit Text Sheet

struct EditTextSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    @Binding var text: String
    var isMultiline: Bool = false
    var placeholder: String = ""
    let onSave: () -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                if isMultiline {
                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text(placeholder.isEmpty ? "Enter text..." : placeholder)
                                .foregroundColor(.secondary)
                                .padding(.top, 16)
                                .padding(.leading, 20)
                        }
                        
                        TextEditor(text: $text)
                            .padding(8)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding()
                    }
                } else {
                    TextField(title, text: $text)
                        .textFieldStyle(.roundedBorder)
                        .padding()
                }
                
                Spacer()
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

// MARK: - Add Step Sheet

struct AddStepSheet: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var idea: Idea
    @Binding var text: String
    @State private var selectedDate = Date().addingTimeInterval(86400 * 3) // 3 days from now
    
    var body: some View {
        NavigationView {
            Form {
                Section("Step Description") {
                    TextField("What needs to be done?", text: $text)
                }
                
                Section("Due Date") {
                    DatePicker("Due Date", selection: $selectedDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Add New Step")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addStep()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .disabled(text.isEmpty)
                }
            }
        }
    }
    
    private func addStep() {
        let newStep = ActionStep(context: viewContext)
        newStep.id = UUID()
        newStep.text = text
        newStep.isCompleted = false
        newStep.order = Int16(idea.stepsArray.count)
        newStep.dueDate = selectedDate
        newStep.idea = idea
        
        try? viewContext.save()
        text = ""
    }
}

// MARK: - Date Picker Sheet

struct DatePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var date: Date
    let onSave: () -> Void
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker("Due Date", selection: $date, displayedComponents: [.date])
                    .datePickerStyle(.graphical)
                    .padding()
                
                Spacer()
            }
            .navigationTitle("Change Due Date")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}
