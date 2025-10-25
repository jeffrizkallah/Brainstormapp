//
//  MeetingAIProcessor.swift
//  BrainstormApp
//
//  Handles meeting transcription and AI-powered summarization
//

import Foundation

struct MeetingSummary {
    let title: String
    let summary: String
    let keyPoints: [(text: String, timestamp: String)]
    let actionItems: [(text: String, assignedTo: String?, dueDate: Date?)]
    let participants: [String]
}

class MeetingAIProcessor: ObservableObject {
    // Use the same API key as AIProcessor
    private let apiKey = "YOUR_OPENAI_API_KEY_HERE"
    
    private let whisperURL = "https://api.openai.com/v1/audio/transcriptions"
    private let chatURL = "https://api.openai.com/v1/chat/completions"
    
    // MARK: - Transcription
    
    func transcribeAudio(audioURL: URL) async throws -> String {
        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: whisperURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add model parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        body.append("whisper-1\r\n".data(using: .utf8)!)
        
        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"audio.m4a\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        
        let audioData = try Data(contentsOf: audioURL)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add timestamp parameter for better meeting analysis
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"response_format\"\r\n\r\n".data(using: .utf8)!)
        body.append("verbose_json\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NSError(domain: "Transcription", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to transcribe audio"])
        }
        
        let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let text = jsonResponse?["text"] as? String else {
            throw NSError(domain: "Transcription", code: 2, userInfo: [NSLocalizedDescriptionKey: "No text in response"])
        }
        
        return text
    }
    
    // MARK: - Meeting Summary Generation
    
    func generateMeetingSummary(from transcript: String) async throws -> MeetingSummary {
        let prompt = """
        You are an expert meeting assistant. Analyze this meeting transcript and create a comprehensive summary.
        
        Provide:
        1. A concise, descriptive title (max 60 characters) that captures the meeting's main topic
        2. A detailed summary (6-8 sentences) covering:
           - Meeting purpose and context
           - Key decisions made
           - Main discussion points
           - Overall outcomes
           - Next steps or follow-ups
        3. Key points (5-8 important highlights from the discussion)
        4. Action items (tasks identified with who should do them and realistic due dates)
        5. Participants mentioned in the meeting (extract names if available)
        
        Meeting Transcript:
        "\(transcript)"
        
        Respond ONLY with valid JSON in this exact format:
        {
          "title": "Meeting title here",
          "summary": "Comprehensive 6-8 sentence summary covering purpose, decisions, discussion, outcomes, and next steps",
          "keyPoints": [
            {"text": "Key point 1", "timestamp": "0:45"},
            {"text": "Key point 2", "timestamp": "3:20"}
          ],
          "actionItems": [
            {"text": "Action item description", "assignedTo": "Person Name or null", "daysFromNow": 3},
            {"text": "Another action", "assignedTo": "Another Person", "daysFromNow": 7}
          ],
          "participants": ["Name 1", "Name 2"]
        }
        
        Notes:
        - For timestamps, estimate based on transcript flow (format as MM:SS)
        - If no one is assigned to an action, use null
        - If no participants are mentioned, return empty array
        - Make action items specific and actionable
        """
        
        var request = URLRequest(url: URL(string: chatURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody: [String: Any] = [
            "model": "gpt-4",
            "messages": [
                ["role": "system", "content": "You are an expert meeting assistant that creates detailed, actionable meeting summaries. Always respond with valid JSON."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NSError(domain: "SummaryGeneration", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to generate summary"])
        }
        
        // Parse response
        let jsonResponse = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = jsonResponse?["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw NSError(domain: "SummaryGeneration", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
        }
        
        return try parseMeetingSummaryFromJSON(content)
    }
    
    // MARK: - JSON Parsing
    
    private func parseMeetingSummaryFromJSON(_ jsonString: String) throws -> MeetingSummary {
        // Clean up potential markdown formatting
        let cleanedString = jsonString
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let jsonData = cleanedString.data(using: .utf8) else {
            throw NSError(domain: "Parsing", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON data"])
        }
        
        let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
        
        guard let title = json?["title"] as? String,
              let summary = json?["summary"] as? String else {
            throw NSError(domain: "Parsing", code: 2, userInfo: [NSLocalizedDescriptionKey: "Missing required fields"])
        }
        
        // Parse key points
        var keyPoints: [(text: String, timestamp: String)] = []
        if let keyPointsArray = json?["keyPoints"] as? [[String: Any]] {
            for kp in keyPointsArray {
                if let text = kp["text"] as? String {
                    let timestamp = kp["timestamp"] as? String ?? ""
                    keyPoints.append((text: text, timestamp: timestamp))
                }
            }
        }
        
        // Parse action items
        var actionItems: [(text: String, assignedTo: String?, dueDate: Date?)] = []
        if let actionItemsArray = json?["actionItems"] as? [[String: Any]] {
            for item in actionItemsArray {
                if let text = item["text"] as? String {
                    let assignedTo = item["assignedTo"] as? String
                    let daysFromNow = item["daysFromNow"] as? Int ?? 7
                    let dueDate = Calendar.current.date(byAdding: .day, value: daysFromNow, to: Date())
                    actionItems.append((text: text, assignedTo: assignedTo, dueDate: dueDate))
                }
            }
        }
        
        // Parse participants
        let participants = json?["participants"] as? [String] ?? []
        
        return MeetingSummary(
            title: title,
            summary: summary,
            keyPoints: keyPoints,
            actionItems: actionItems,
            participants: participants
        )
    }
}
