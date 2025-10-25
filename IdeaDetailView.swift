//
//  IdeaDetailView.swift
//  BrainstormApp
//
//  Detailed view of an idea with action steps
//

import SwiftUI
import CoreData

struct IdeaDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var idea: Idea
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Title Section
                    VStack(alignment: .leading, spacing: 8) {
                        Text(idea.title ?? "Untitled Idea")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text(idea.createdAt ?? Date(), style: .date)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    
                    // Summary Section
                    if let summary = idea.summary, !summary.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Summary")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(summary)
                                .font(.body)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.1))
                        )
                        .padding(.horizontal)
                    }
                    
                    // Action Steps
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Action Steps")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal)
                        
                        ForEach(idea.stepsArray) { step in
                            ActionStepRow(step: step)
                        }
                    }
                    
                    // Original Transcript
                    if let transcript = idea.transcript, !transcript.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Original Transcript")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(transcript)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.1))
                        )
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Action Step Row

struct ActionStepRow: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var step: ActionStep
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Checkbox
            Button(action: toggleCompleted) {
                Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(step.isCompleted ? .green : .gray)
            }
            
            // Step Content
            VStack(alignment: .leading, spacing: 6) {
                Text(step.text ?? "")
                    .font(.body)
                    .strikethrough(step.isCompleted, color: .gray)
                    .foregroundColor(step.isCompleted ? .secondary : .primary)
                
                if let dueDate = step.dueDate {
                    HStack(spacing: 4) {
                        Image(systemName: "calendar")
                            .font(.caption)
                        
                        Text(dueDate, style: .date)
                            .font(.caption)
                    }
                    .foregroundColor(dueDate < Date() && !step.isCompleted ? .red : .secondary)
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
        withAnimation {
            step.isCompleted.toggle()
            try? viewContext.save()
        }
    }
}
