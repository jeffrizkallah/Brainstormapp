//
//  ContentView.swift
//  BrainstormApp
//
//  Main view showing list of ideas and record button
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var audioRecorder = AudioRecorderManager()
    @StateObject private var aiProcessor = AIProcessor()
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Idea.createdAt, ascending: false)],
        animation: .default)
    private var ideas: FetchedResults<Idea>
    
    @State private var isRecording = false
    @State private var showingProcessing = false
    @State private var selectedIdea: Idea?
    
    var body: some View {
        NavigationView {
            ZStack {
                // Main Content
                VStack(spacing: 0) {
                    // Ideas List
                    if ideas.isEmpty {
                        emptyStateView
                    } else {
                        ideaList
                    }
                }
                .navigationTitle("Ideas")
                .navigationBarTitleDisplayMode(.large)
                
                // Recording Button (Floating)
                VStack {
                    Spacer()
                    recordButton
                        .padding(.bottom, 30)
                }
            }
            .sheet(item: $selectedIdea) { idea in
                IdeaDetailView(idea: idea)
            }
            .overlay(
                Group {
                    if showingProcessing {
                        processingOverlay
                    }
                }
            )
        }
    }
    
    // MARK: - Subviews
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "lightbulb.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.gray.opacity(0.3))
            
            Text("No Ideas Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.gray)
            
            Text("Tap the button below to record\nyour first brainstorm")
                .font(.body)
                .foregroundColor(.gray.opacity(0.8))
                .multilineTextAlignment(.center)
            
            Spacer()
            Spacer()
        }
    }
    
    private var ideaList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(ideas) { idea in
                    IdeaCard(idea: idea)
                        .onTapGesture {
                            selectedIdea = idea
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                deleteIdea(idea)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
            .padding(.bottom, 100)
        }
    }
    
    private var recordButton: some View {
        Button(action: toggleRecording) {
            ZStack {
                Circle()
                    .fill(isRecording ? Color.red : Color.blue)
                    .frame(width: 70, height: 70)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(isRecording ? 1.1 : 1.0)
        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isRecording)
    }
    
    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                
                Text("Processing your idea...")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
            )
            .shadow(radius: 20)
        }
    }
    
    // MARK: - Actions
    
    private func toggleRecording() {
        if isRecording {
            stopRecording()
        } else {
            startRecording()
        }
    }
    
    private func startRecording() {
        isRecording = true
        audioRecorder.startRecording()
    }
    
    private func stopRecording() {
        isRecording = false
        audioRecorder.stopRecording()
        processRecording()
    }
    
    private func processRecording() {
        showingProcessing = true
        
        Task {
            do {
                // Get the audio file URL from recorder
                guard let audioURL = audioRecorder.audioFileURL else {
                    throw NSError(domain: "Recording", code: 1, userInfo: [NSLocalizedDescriptionKey: "No audio file found"])
                }
                
                // Transcribe audio
                let transcript = try await aiProcessor.transcribeAudio(audioURL: audioURL)
                
                // Generate plan from transcript
                let plan = try await aiProcessor.generatePlan(from: transcript)
                
                // Save to Core Data
                await MainActor.run {
                    saveIdea(transcript: transcript, plan: plan)
                    showingProcessing = false
                }
                
            } catch {
                await MainActor.run {
                    showingProcessing = false
                    print("Error processing: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func saveIdea(transcript: String, plan: GeneratedPlan) {
        let newIdea = Idea(context: viewContext)
        newIdea.id = UUID()
        newIdea.createdAt = Date()
        newIdea.transcript = transcript
        newIdea.title = plan.title
        newIdea.summary = plan.summary
        
        // Save action steps
        for (index, stepText) in plan.actionSteps.enumerated() {
            let step = ActionStep(context: viewContext)
            step.id = UUID()
            step.text = stepText
            step.isCompleted = false
            step.order = Int16(index)
            step.dueDate = plan.dueDates[index]
            step.idea = newIdea
        }
        
        do {
            try viewContext.save()
        } catch {
            print("Error saving: \(error.localizedDescription)")
        }
    }
    
    private func deleteIdea(_ idea: Idea) {
        withAnimation {
            viewContext.delete(idea)
            try? viewContext.save()
        }
    }
}

// MARK: - Idea Card Component

struct IdeaCard: View {
    @ObservedObject var idea: Idea
    
    var completionPercentage: Double {
        let steps = idea.stepsArray
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Title
            Text(idea.title ?? "Untitled Idea")
                .font(.headline)
                .fontWeight(.semibold)
                .lineLimit(2)
            
            // Summary
            if let summary = idea.summary, !summary.isEmpty {
                Text(summary)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            // Progress and Date
            HStack {
                // Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.blue)
                            .frame(width: geometry.size.width * completionPercentage, height: 6)
                    }
                }
                .frame(height: 6)
                
                // Completion Text
                Text("\(Int(completionPercentage * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 40, alignment: .trailing)
            }
            
            // Date
            Text(idea.createdAt ?? Date(), style: .relative)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
    }
}
