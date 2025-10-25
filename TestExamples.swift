//
//  TestExamples.swift
//  BrainstormApp
//
//  Example data and mock responses for testing
//  DO NOT include this file in production builds
//

import Foundation

// MARK: - Example Transcripts

let exampleTranscripts = [
    """
    I want to start a podcast about technology and innovation. 
    I'm thinking it could be a weekly show where I interview founders 
    and developers about their projects. I need to figure out equipment, 
    hosting, and how to get guests.
    """,
    
    """
    I should really organize my garage this weekend. There's so much stuff 
    piled up and I can't even park my car in there anymore. I need to sort 
    through everything, maybe donate some things, and set up some shelves.
    """,
    
    """
    I've been wanting to learn Spanish for years. I think I should finally 
    commit to it. Maybe I could use an app like Duolingo, find a language 
    exchange partner, and watch some Spanish TV shows with subtitles.
    """,
    
    """
    I have an idea for a mobile app that helps people track their carbon 
    footprint. It would calculate emissions from daily activities like 
    driving, flights, and food choices, then suggest ways to reduce them.
    """
]

// MARK: - Example GPT-4 Responses

let exampleGPT4Response = """
{
  "title": "Launch a Tech Innovation Podcast",
  "summary": "Create a weekly podcast featuring interviews with founders and developers, covering technology trends and innovative projects in the startup ecosystem.",
  "steps": [
    {
      "text": "Research and purchase podcast equipment (microphone, headphones, audio interface)",
      "daysFromNow": 3
    },
    {
      "text": "Choose and set up podcast hosting platform (Anchor, Buzzsprout, or Podbean)",
      "daysFromNow": 5
    },
    {
      "text": "Create podcast branding (name, logo, cover art)",
      "daysFromNow": 7
    },
    {
      "text": "Develop interview questions template and episode format",
      "daysFromNow": 10
    },
    {
      "text": "Reach out to potential guests and schedule first 3 interviews",
      "daysFromNow": 14
    },
    {
      "text": "Record and edit pilot episode",
      "daysFromNow": 21
    },
    {
      "text": "Launch podcast on major platforms and promote on social media",
      "daysFromNow": 28
    }
  ]
}
"""

// MARK: - Example Whisper API Response

let exampleWhisperResponse = """
{
  "text": "I want to start a podcast about technology and innovation. I'm thinking it could be a weekly show where I interview founders and developers about their projects. I need to figure out equipment, hosting, and how to get guests."
}
"""

// MARK: - Mock API Responses for Testing

class MockAPIResponses {
    static let transcriptionSuccess = """
    {
      "text": "This is a test transcription of my idea. I want to build something amazing."
    }
    """
    
    static let planGenerationSuccess = """
    {
      "title": "Test Idea",
      "summary": "This is a test summary of the idea.",
      "steps": [
        {"text": "First step", "daysFromNow": 2},
        {"text": "Second step", "daysFromNow": 5},
        {"text": "Third step", "daysFromNow": 7}
      ]
    }
    """
    
    static let transcriptionError = """
    {
      "error": {
        "message": "Invalid API key",
        "type": "invalid_request_error"
      }
    }
    """
}

// MARK: - Test Data Generator

struct TestDataGenerator {
    /// Creates sample ideas for preview/testing
    static func createSampleIdeas(context: NSManagedObjectContext) {
        let ideas = [
            (
                title: "Start a Tech Podcast",
                summary: "Weekly show interviewing founders and developers",
                steps: [
                    "Research equipment",
                    "Set up hosting platform",
                    "Create branding",
                    "Record pilot episode"
                ]
            ),
            (
                title: "Organize Garage",
                summary: "Clean and organize to fit car inside",
                steps: [
                    "Sort items into keep/donate/trash",
                    "Donate unused items",
                    "Install shelving units",
                    "Organize remaining items"
                ]
            ),
            (
                title: "Learn Spanish",
                summary: "Commit to learning Spanish through multiple methods",
                steps: [
                    "Download Duolingo and complete first lesson",
                    "Find language exchange partner online",
                    "Watch Spanish show with subtitles",
                    "Practice 15 minutes daily"
                ]
            )
        ]
        
        for (index, ideaData) in ideas.enumerated() {
            let idea = Idea(context: context)
            idea.id = UUID()
            idea.createdAt = Date().addingTimeInterval(TimeInterval(-index * 86400))
            idea.title = ideaData.title
            idea.summary = ideaData.summary
            idea.transcript = "This is the original transcript..."
            
            for (stepIndex, stepText) in ideaData.steps.enumerated() {
                let step = ActionStep(context: context)
                step.id = UUID()
                step.text = stepText
                step.isCompleted = Bool.random() // Random completion for testing
                step.order = Int16(stepIndex)
                step.dueDate = Calendar.current.date(
                    byAdding: .day,
                    value: (stepIndex + 1) * 3,
                    to: Date()
                )
                step.idea = idea
            }
        }
        
        try? context.save()
    }
}

// MARK: - Testing Configuration

struct TestConfig {
    /// Use this to test without making real API calls
    static let useMockAPI = false
    
    /// Mock API key for testing (not real)
    static let mockAPIKey = "sk-test-mock-key-not-real"
    
    /// Test prompts to try
    static let testPrompts = [
        "I want to start exercising more regularly",
        "I should learn to cook better meals",
        "I need to save money for a vacation",
        "I want to write a book about my experiences"
    ]
}

// MARK: - Debug Helpers

extension AIProcessor {
    /// Test transcription without real audio file
    func testTranscription() async {
        print("🧪 Testing transcription...")
        print("Expected output: Transcribed text string")
        print("Check console for API response")
    }
    
    /// Test plan generation with sample transcript
    func testPlanGeneration() async {
        print("🧪 Testing plan generation...")
        let sampleTranscript = "I want to start a garden in my backyard"
        
        do {
            let plan = try await generatePlan(from: sampleTranscript)
            print("✅ Plan generated successfully:")
            print("   Title: \(plan.title)")
            print("   Summary: \(plan.summary)")
            print("   Steps: \(plan.actionSteps.count)")
        } catch {
            print("❌ Error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Usage Examples

/*
 
 To test with sample data:
 
 1. In ContentView or IdeaDetailView preview:
 
 struct ContentView_Previews: PreviewProvider {
     static var previews: some View {
         let context = PersistenceController.preview.container.viewContext
         TestDataGenerator.createSampleIdeas(context: context)
         
         return ContentView()
             .environment(\.managedObjectContext, context)
     }
 }
 
 2. To test API without recording:
 
 Button("Test API") {
     Task {
         let processor = AIProcessor()
         await processor.testPlanGeneration()
     }
 }
 
 3. To use mock responses:
 
 Set TestConfig.useMockAPI = true
 Then modify AIProcessor to check this flag
 
 */

// MARK: - Common Test Scenarios

enum TestScenario {
    case noIdeas
    case fewIdeas
    case manyIdeas
    case allCompleted
    case noneCompleted
    case mixedCompletion
    
    var description: String {
        switch self {
        case .noIdeas: return "Empty state"
        case .fewIdeas: return "1-3 ideas"
        case .manyIdeas: return "10+ ideas"
        case .allCompleted: return "All steps done"
        case .noneCompleted: return "No steps done"
        case .mixedCompletion: return "Some steps done"
        }
    }
}
