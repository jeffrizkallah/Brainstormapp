//
//  AIProcessor.swift
//  BrainstormApp
//
//  Handles AI transcription and plan generation using OpenAI APIs
//

import Foundation

struct GeneratedPlan {
    let title: String
    let summary: String
    let actionSteps: [String]
    let dueDates: [Date]
}

struct WhisperResponse: Codable {
    let text: String
}

struct ChatCompletionResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: Message
    }
    
    struct Message: Codable {
        let content: String
    }
}

class AIProcessor: ObservableObject {
    // IMPORTANT: Replace with your actual OpenAI API key
    // Get your key from: https://platform.openai.com/api-keys
    private let apiKey = "YOUR_OPENAI_API_KEY_HERE"
    
    private let whisperURL = "https://api.openai.com/v1/audio/transcriptions"
    private let chatURL = "https://api.openai.com/v1/chat/completions"
    
    // MARK: - Transcription
    
    func transcribeAudio(audioURL: URL) async throws -> String {
        // Create multipart form data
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
        
        // End boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NSError(domain: "Transcription", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to transcribe audio"])
        }
        
        let whisperResponse = try JSONDecoder().decode(WhisperResponse.self, from: data)
        return whisperResponse.text
    }
    
    // MARK: - Plan Generation
    
    func generatePlan(from transcript: String) async throws -> GeneratedPlan {
        let prompt = """
        You are a helpful assistant that converts voice brainstorms into actionable plans.
        
        Based on the following transcript, create:
        1. A short, catchy title (max 60 characters)
        2. A detailed summary (4-6 sentences) that captures the essence, motivation, key objectives, and potential impact of this idea
        3. A list of 5-8 small, specific, actionable steps to accomplish this idea
        4. Suggested due dates for each step (spread realistically over the next 1-6 weeks based on complexity)
        
        Make the summary engaging and comprehensive. Include:
        - What the idea is about
        - Why it matters or what problem it solves
        - Key goals or expected outcomes
        - Any important context or considerations
        
        Transcript: "\(transcript)"
        
        Respond ONLY with valid JSON in this exact format:
        {
          "title": "Title here",
          "summary": "Detailed 4-6 sentence summary here that provides comprehensive context and motivation",
          "steps": [
            {"text": "Step 1", "daysFromNow": 2},
            {"text": "Step 2", "daysFromNow": 5}
          ]
        }
        """
        
        var request = URLRequest(url: URL(string: chatURL)!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody: [String: Any] = [
            "model": "gpt-4",
            "messages": [
                ["role": "system", "content": "You are a helpful assistant that creates actionable plans from brainstorms. Always respond with valid JSON."],
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw NSError(domain: "PlanGeneration", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to generate plan"])
        }
        
        let chatResponse = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
        guard let content = chatResponse.choices.first?.message.content else {
            throw NSError(domain: "PlanGeneration", code: 2, userInfo: [NSLocalizedDescriptionKey: "No response content"])
        }
        
        // Parse the JSON response
        return try parsePlanFromJSON(content)
    }
    
    private func parsePlanFromJSON(_ jsonString: String) throws -> GeneratedPlan {
        // Clean up the response in case GPT adds markdown formatting
        let cleanedString = jsonString
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard let jsonData = cleanedString.data(using: .utf8) else {
            throw NSError(domain: "PlanGeneration", code: 3, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON data"])
        }
        
        let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
        
        guard let title = json?["title"] as? String,
              let summary = json?["summary"] as? String,
              let stepsArray = json?["steps"] as? [[String: Any]] else {
            throw NSError(domain: "PlanGeneration", code: 4, userInfo: [NSLocalizedDescriptionKey: "Invalid JSON structure"])
        }
        
        var steps: [String] = []
        var dueDates: [Date] = []
        
        for stepDict in stepsArray {
            if let stepText = stepDict["text"] as? String,
               let daysFromNow = stepDict["daysFromNow"] as? Int {
                steps.append(stepText)
                let dueDate = Calendar.current.date(byAdding: .day, value: daysFromNow, to: Date()) ?? Date()
                dueDates.append(dueDate)
            }
        }
        
        return GeneratedPlan(
            title: title,
            summary: summary,
            actionSteps: steps,
            dueDates: dueDates
        )
    }
}
