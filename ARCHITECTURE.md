# BrainstormApp Architecture

## 🏗️ App Structure

```
BrainstormApp/
│
├── 📱 UI Layer (SwiftUI)
│   ├── BrainstormApp.swift         → App entry point
│   ├── ContentView.swift           → Main list view + record button
│   └── IdeaDetailView.swift        → Detailed plan view
│
├── 🎙️ Audio Layer
│   └── AudioRecorderManager.swift  → Records voice input
│
├── 🤖 AI Layer
│   └── AIProcessor.swift           → Whisper + GPT integration
│
└── 💾 Data Layer (Core Data)
    ├── BrainstormModel.xcdatamodeld → Data model definition
    ├── Persistence.swift            → Core Data stack
    └── DataModel.swift              → Model extensions
```

## 🔄 User Flow

```
1. User taps record button
   ↓
2. AudioRecorderManager captures audio
   ↓
3. Audio saved to device storage
   ↓
4. AIProcessor sends to Whisper API
   ↓
5. Transcript returned
   ↓
6. AIProcessor sends transcript to GPT-4
   ↓
7. GPT-4 returns structured plan
   ↓
8. Data saved to Core Data
   ↓
9. UI updates automatically
   ↓
10. User sees new idea in list
```

## 📊 Data Model

```
┌─────────────────────────────────┐
│          Idea                    │
├─────────────────────────────────┤
│ id: UUID                         │
│ createdAt: Date                  │
│ transcript: String?              │
│ title: String?                   │
│ summary: String?                 │
│                                  │
│ steps: [ActionStep] ────────┐   │
└─────────────────────────────┘   │
                                   │
                  ┌────────────────┘
                  │
                  ↓
        ┌─────────────────────────────┐
        │       ActionStep             │
        ├─────────────────────────────┤
        │ id: UUID                     │
        │ text: String?                │
        │ isCompleted: Bool            │
        │ order: Int16                 │
        │ dueDate: Date?               │
        │                              │
        │ idea: Idea                   │
        └─────────────────────────────┘
```

## 🔌 API Integration

### Whisper API (Transcription)
```
Endpoint: https://api.openai.com/v1/audio/transcriptions
Method: POST (multipart/form-data)
Input: Audio file (.m4a)
Output: { "text": "transcribed text..." }
Cost: ~$0.006 per minute
```

### GPT-4 API (Plan Generation)
```
Endpoint: https://api.openai.com/v1/chat/completions
Method: POST (JSON)
Input: Transcript text + prompt
Output: { "title": "...", "summary": "...", "steps": [...] }
Cost: ~$0.03 per request
```

## 🎨 UI Components

### ContentView
- **Purpose**: Main screen showing all ideas
- **Key Elements**:
  - Navigation bar with title
  - Scrollable list of IdeaCards
  - Floating record button
  - Empty state when no ideas
  - Processing overlay during AI work

### IdeaCard
- **Purpose**: Compact view of a single idea
- **Shows**:
  - Title
  - Summary
  - Progress bar
  - Completion percentage
  - Creation date

### IdeaDetailView
- **Purpose**: Full view of an idea's action plan
- **Shows**:
  - Full title
  - Complete summary
  - All action steps with checkboxes
  - Due dates for each step
  - Original transcript
  - Mark steps complete

### ActionStepRow
- **Purpose**: Individual step in the plan
- **Interactive**:
  - Tap checkbox to complete
  - Shows due date
  - Strikes through when done
  - Highlights overdue items

## 💡 Key Features

### Offline Support
- ✅ All data stored locally with Core Data
- ✅ Can record without internet
- ❌ Needs internet for transcription/AI processing
- ✅ Previously created ideas work offline

### Real-time Updates
- Uses SwiftUI's @FetchRequest for automatic updates
- Changes to Core Data immediately reflect in UI
- No manual refresh needed

### Data Persistence
- Core Data ensures data survives app restarts
- Automatic saving after each operation
- Cascade delete removes steps when idea deleted

## 🔒 Security & Privacy

### Permissions Required
- **Microphone**: To record voice ideas
- **Declared in**: Info.plist

### Data Storage
- **Local**: All ideas stored on device
- **Not synced**: No iCloud or cloud backup by default
- **Private**: Data never leaves device except for API calls

### API Communication
- **HTTPS only**: Encrypted transmission
- **Your API key**: Keep it secret, never share
- **Audio files**: Deleted after transcription
- **OpenAI policy**: They don't train on API data

## ⚡ Performance

### Optimizations
- Lazy loading of idea list
- Audio files deleted after processing
- Efficient Core Data fetching
- SwiftUI native performance

### Resource Usage
- **Storage**: ~1-5 MB per idea (with audio deleted)
- **Memory**: Minimal, SwiftUI handles efficiently
- **Battery**: Recording uses power, but brief usage
- **Network**: Only during AI processing

## 🧪 Testing Strategy

### Unit Testing
- Test Core Data model
- Test JSON parsing
- Test date calculations

### UI Testing
- Test recording flow
- Test idea creation
- Test step completion
- Test deletion

### Integration Testing
- Test API calls (with test key)
- Test offline behavior
- Test permission handling

## 🚀 Deployment

### Development
1. Run in Xcode simulator
2. Test on physical device
3. Check microphone works
4. Verify API integration

### Production
1. Set version numbers
2. Create app icons
3. Configure signing
4. Archive and upload
5. Submit to App Store

## 📈 Scalability

### Current Capacity
- Unlimited ideas stored locally
- Limited by device storage only
- No server required

### Future Enhancements
- iCloud sync between devices
- Voice commands
- Sharing ideas
- Templates for common goals
- Recurring tasks
- Team collaboration
- Export to other apps

## 🛠️ Troubleshooting

### Common Issues

**Build fails:**
- Clean build folder
- Check Core Data model name
- Verify all files imported

**Recording doesn't work:**
- Check Info.plist permission
- Reset simulator
- Reinstall app

**API errors:**
- Verify API key
- Check internet connection
- Confirm billing enabled
- Check OpenAI status page

**Core Data crashes:**
- Delete app (clears database)
- Reinstall
- Check entity definitions match code

## 📚 Code Quality

### Best Practices Used
- ✅ MVVM architecture pattern
- ✅ Separation of concerns
- ✅ Reusable components
- ✅ Error handling
- ✅ Clear naming conventions
- ✅ Comments for complex logic
- ✅ SwiftUI best practices

### Code Organization
- Each file has single responsibility
- Models separated from views
- Business logic in dedicated classes
- Constants and configuration centralized

## 🎓 Learning Points

For beginners, this project demonstrates:
- SwiftUI app structure
- Core Data integration
- API communication
- Audio recording
- Async/await patterns
- Error handling
- JSON parsing
- State management

---

This architecture is designed to be:
- **Simple**: Easy to understand and modify
- **Robust**: Handles errors gracefully
- **Extensible**: Easy to add features
- **Performant**: Efficient resource usage
- **Private**: User data stays on device
