//
//  ContentView.swift
//  BrainstormApp - Enhanced Version
//
//  Main view with improved UI and functionality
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
    @State private var searchText = ""
    @State private var selectedFilter: FilterOption = .all
    @State private var showingSettings = false
    
    enum FilterOption: String, CaseIterable {
        case all = "All"
        case inProgress = "In Progress"
        case completed = "Completed"
        case notStarted = "Not Started"
    }
    
    var filteredIdeas: [Idea] {
        var filtered = Array(ideas)
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { idea in
                (idea.title?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (idea.summary?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        
        // Apply completion filter
        switch selectedFilter {
        case .all:
            break
        case .inProgress:
            filtered = filtered.filter { idea in
                let progress = calculateProgress(for: idea)
                return progress > 0 && progress < 100
            }
        case .completed:
            filtered = filtered.filter { calculateProgress(for: $0) == 100 }
        case .notStarted:
            filtered = filtered.filter { calculateProgress(for: $0) == 0 }
        }
        
        return filtered
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Main Content
                VStack(spacing: 0) {
                    // Search Bar
                    SearchBar(text: $searchText)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    
                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(FilterOption.allCases, id: \.self) { filter in
                                FilterChip(
                                    title: filter.rawValue,
                                    isSelected: selectedFilter == filter
                                ) {
                                    withAnimation {
                                        selectedFilter = filter
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    
                    // Ideas List
                    if filteredIdeas.isEmpty {
                        emptyStateView
                    } else {
                        ideaList
                    }
                }
                .navigationTitle("Ideas")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showingSettings.toggle() }) {
                            Image(systemName: "gearshape.fill")
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                // Recording Button (Floating)
                VStack {
                    Spacer()
                    recordButton
                        .padding(.bottom, 30)
                }
            }
            .sheet(item: $selectedIdea) { idea in
                EnhancedIdeaDetailView(idea: idea)
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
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
            
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "lightbulb.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
            }
            
            Text(searchText.isEmpty ? "No Ideas Yet" : "No Results Found")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text(searchText.isEmpty ? "Tap the microphone below to record\nyour first brilliant idea" : "Try adjusting your search or filters")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
    }
    
    private var ideaList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(filteredIdeas, id: \.id) { idea in
                    EnhancedIdeaCard(idea: idea)
                        .onTapGesture {
                            selectedIdea = idea
                        }
                        .contextMenu {
                            Button {
                                shareIdea(idea)
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            
                            Button(role: .destructive) {
                                deleteIdea(idea)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding()
            .padding(.bottom, 100)
        }
    }
    
    private var recordButton: some View {
        Button(action: toggleRecording) {
            ZStack {
                // Outer ring animation
                if isRecording {
                    Circle()
                        .stroke(Color.red.opacity(0.3), lineWidth: 4)
                        .frame(width: 90, height: 90)
                        .scaleEffect(isRecording ? 1.2 : 1.0)
                        .opacity(isRecording ? 0 : 1)
                        .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: isRecording)
                }
                
                // Main button
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: isRecording ? [.red, .red.opacity(0.8)] : [.blue, .blue.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                    .shadow(color: isRecording ? .red.opacity(0.4) : .blue.opacity(0.4), radius: 15, x: 0, y: 5)
                
                Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(isRecording ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: isRecording)
    }
    
    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Animated loader
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 4)
                        .frame(width: 60, height: 60)
                    
                    Circle()
                        .trim(from: 0, to: 0.7)
                        .stroke(Color.white, lineWidth: 4)
                        .frame(width: 60, height: 60)
                        .rotationEffect(.degrees(-90))
                        .rotationEffect(.degrees(showingProcessing ? 360 : 0))
                        .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: showingProcessing)
                }
                
                VStack(spacing: 8) {
                    Text("Processing your idea...")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Transcribing audio and generating action plan")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(radius: 30)
            )
        }
    }
    
    // MARK: - Helper Functions
    
    private func calculateProgress(for idea: Idea) -> Double {
        let steps = idea.stepsArray
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count) * 100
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
                guard let audioURL = audioRecorder.audioFileURL else {
                    throw NSError(domain: "Recording", code: 1, userInfo: [NSLocalizedDescriptionKey: "No audio file found"])
                }
                
                let transcript = try await aiProcessor.transcribeAudio(audioURL: audioURL)
                let plan = try await aiProcessor.generatePlan(from: transcript)
                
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
        withAnimation {
            let newIdea = Idea(context: viewContext)
            newIdea.id = UUID()
            newIdea.createdAt = Date()
            newIdea.transcript = transcript
            newIdea.title = plan.title
            newIdea.summary = plan.summary
            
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
    }
    
    private func deleteIdea(_ idea: Idea) {
        withAnimation {
            viewContext.delete(idea)
            try? viewContext.save()
        }
    }
    
    private func shareIdea(_ idea: Idea) {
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

// MARK: - Enhanced Idea Card

struct EnhancedIdeaCard: View {
    @ObservedObject var idea: Idea
    
    var completionPercentage: Double {
        let steps = idea.stepsArray
        guard !steps.isEmpty else { return 0 }
        let completed = steps.filter { $0.isCompleted }.count
        return Double(completed) / Double(steps.count)
    }
    
    var statusColor: Color {
        if completionPercentage == 1.0 { return .green }
        if completionPercentage > 0 { return .blue }
        return .gray
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with status indicator
            HStack {
                Circle()
                    .fill(statusColor)
                    .frame(width: 8, height: 8)
                
                Text(statusText)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(statusColor)
                
                Spacer()
                
                Text(idea.createdAt ?? Date(), style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            .padding(.top, 12)
            
            // Content
            VStack(alignment: .leading, spacing: 12) {
                // Title with icon
                HStack(spacing: 8) {
                    Text(idea.title ?? "Untitled Idea")
                        .font(.title3)
                        .fontWeight(.bold)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Summary
                if let summary = idea.summary, !summary.isEmpty {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
                
                // Stats row
                HStack(spacing: 16) {
                    Label("\(idea.stepsArray.count)", systemImage: "list.bullet")
                    Label("\(idea.stepsArray.filter { $0.isCompleted }.count)", systemImage: "checkmark.circle.fill")
                    
                    Spacer()
                    
                    // Completion percentage
                    Text("\(Int(completionPercentage * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(statusColor)
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                // Enhanced Progress Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.15))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [statusColor, statusColor.opacity(0.7)]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * completionPercentage, height: 8)
                    }
                }
                .frame(height: 8)
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(statusColor.opacity(0.2), lineWidth: 1)
        )
    }
    
    var statusText: String {
        if completionPercentage == 1.0 { return "Completed" }
        if completionPercentage > 0 { return "In Progress" }
        return "Not Started"
    }
}

// MARK: - Search Bar

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search ideas...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(.systemGray6))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(20)
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Support") {
                    Link(destination: URL(string: "https://support.example.com")!) {
                        Label("Help & Support", systemImage: "questionmark.circle")
                    }
                    
                    Link(destination: URL(string: "https://example.com/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                }
            }
            .navigationTitle("Settings")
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
