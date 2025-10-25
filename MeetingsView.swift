//
//  MeetingsView.swift
//  BrainstormApp
//
//  Meeting recordings and summaries view
//

import SwiftUI
import CoreData

struct MeetingsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var audioRecorder = AudioRecorderManager()
    @StateObject private var aiProcessor = MeetingAIProcessor()
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Meeting.createdAt, ascending: false)],
        animation: .default)
    private var meetings: FetchedResults<Meeting>
    
    @State private var isRecording = false
    @State private var showingProcessing = false
    @State private var selectedMeeting: Meeting?
    @State private var recordingStartTime: Date?
    @State private var elapsedTime: TimeInterval = 0
    @State private var timer: Timer?
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    if meetings.isEmpty && !isRecording {
                        emptyStateView
                    } else {
                        meetingsList
                    }
                }
                .navigationTitle("Meetings")
                .navigationBarTitleDisplayMode(.large)
                
                // Recording Timer Overlay
                if isRecording {
                    VStack {
                        recordingOverlay
                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Record Button
                VStack {
                    Spacer()
                    recordButton
                        .padding(.bottom, 100) // Space for tab bar
                }
            }
            .sheet(item: $selectedMeeting) { meeting in
                MeetingDetailView(meeting: meeting)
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
                    .fill(Color.purple.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "mic.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.purple)
            }
            
            Text("No Meetings Yet")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Text("Tap the microphone below to\nrecord your first meeting")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Spacer()
            Spacer()
        }
    }
    
    private var meetingsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(meetings, id: \.id) { meeting in
                    MeetingCard(meeting: meeting)
                        .onTapGesture {
                            selectedMeeting = meeting
                        }
                        .contextMenu {
                            Button {
                                shareMeeting(meeting)
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            
                            Button(role: .destructive) {
                                deleteMeeting(meeting)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding()
            .padding(.bottom, 120) // Space for record button and tab bar
        }
    }
    
    private var recordingOverlay: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.red)
                    .frame(width: 12, height: 12)
                    .opacity(0.8)
                    .animation(.easeInOut(duration: 1).repeatForever(), value: isRecording)
                
                Text("Recording")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            Text(formatTime(elapsedTime))
                .font(.system(size: 48, weight: .light, design: .rounded))
                .monospacedDigit()
                .foregroundColor(.white)
        }
        .padding(.vertical, 24)
        .padding(.horizontal, 40)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.8))
                .shadow(color: .black.opacity(0.3), radius: 20)
        )
        .padding(.top, 60)
    }
    
    private var recordButton: some View {
        Button(action: toggleRecording) {
            ZStack {
                // Outer pulse ring for recording
                if isRecording {
                    Circle()
                        .stroke(Color.red.opacity(0.3), lineWidth: 4)
                        .frame(width: 100, height: 100)
                        .scaleEffect(1.5)
                        .opacity(0)
                        .animation(.easeOut(duration: 1.5).repeatForever(autoreverses: false), value: isRecording)
                }
                
                // Main button
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: isRecording ? 
                                [.red, .red.opacity(0.8)] : 
                                [.purple, .purple.opacity(0.8)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                    .shadow(color: isRecording ? .red.opacity(0.4) : .purple.opacity(0.4), 
                           radius: 15, x: 0, y: 5)
                
                Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(isRecording ? 1.05 : 1.0)
    }
    
    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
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
                    Text("Processing meeting...")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Transcribing audio and generating summary")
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
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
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
        withAnimation {
            isRecording = true
            recordingStartTime = Date()
            elapsedTime = 0
        }
        
        audioRecorder.startRecording()
        
        // Start timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let startTime = recordingStartTime {
                elapsedTime = Date().timeIntervalSince(startTime)
            }
        }
    }
    
    private func stopRecording() {
        withAnimation {
            isRecording = false
        }
        
        timer?.invalidate()
        timer = nil
        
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
                
                // Transcribe audio
                let transcript = try await aiProcessor.transcribeAudio(audioURL: audioURL)
                
                // Generate meeting summary
                let summary = try await aiProcessor.generateMeetingSummary(from: transcript)
                
                // Save to Core Data
                await MainActor.run {
                    saveMeeting(transcript: transcript, summary: summary, duration: elapsedTime)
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
    
    private func saveMeeting(transcript: String, summary: MeetingSummary, duration: TimeInterval) {
        withAnimation {
            let newMeeting = Meeting(context: viewContext)
            newMeeting.id = UUID()
            newMeeting.createdAt = Date()
            newMeeting.transcript = transcript
            newMeeting.title = summary.title
            newMeeting.summary = summary.summary
            newMeeting.duration = duration
            newMeeting.participants = summary.participants.joined(separator: ", ")
            
            // Save key points
            for (index, keyPoint) in summary.keyPoints.enumerated() {
                let kp = MeetingKeyPoint(context: viewContext)
                kp.id = UUID()
                kp.text = keyPoint.text
                kp.timestamp = keyPoint.timestamp
                kp.order = Int16(index)
                kp.meeting = newMeeting
            }
            
            // Save action items
            for (index, item) in summary.actionItems.enumerated() {
                let actionItem = MeetingActionItem(context: viewContext)
                actionItem.id = UUID()
                actionItem.text = item.text
                actionItem.assignedTo = item.assignedTo
                actionItem.isCompleted = false
                actionItem.order = Int16(index)
                actionItem.dueDate = item.dueDate
                actionItem.meeting = newMeeting
            }
            
            do {
                try viewContext.save()
            } catch {
                print("Error saving: \(error.localizedDescription)")
            }
        }
    }
    
    private func deleteMeeting(_ meeting: Meeting) {
        withAnimation {
            viewContext.delete(meeting)
            try? viewContext.save()
        }
    }
    
    private func shareMeeting(_ meeting: Meeting) {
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
}

// MARK: - Meeting Card

struct MeetingCard: View {
    @ObservedObject var meeting: Meeting
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Image(systemName: "mic.circle.fill")
                    .foregroundColor(.purple)
                
                Text(meeting.createdAt ?? Date(), style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(meeting.formattedDuration)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.purple)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.purple.opacity(0.1))
                    )
            }
            .padding(.horizontal)
            .padding(.top, 12)
            
            // Content
            VStack(alignment: .leading, spacing: 12) {
                // Title
                HStack {
                    Text(meeting.title ?? "Untitled Meeting")
                        .font(.title3)
                        .fontWeight(.bold)
                        .lineLimit(2)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Summary
                if let summary = meeting.summary, !summary.isEmpty {
                    Text(summary)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
                
                // Stats
                HStack(spacing: 16) {
                    if !meeting.participantsArray.isEmpty {
                        Label("\(meeting.participantsArray.count)", systemImage: "person.2.fill")
                    }
                    
                    Label("\(meeting.keyPointsArray.count)", systemImage: "star.fill")
                    Label("\(meeting.actionItemsArray.count)", systemImage: "checkmark.circle.fill")
                    
                    Spacer()
                    
                    if meeting.completionPercentage > 0 {
                        Text("\(Int(meeting.completionPercentage * 100))%")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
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
                .strokeBorder(Color.purple.opacity(0.2), lineWidth: 1)
        )
    }
}
