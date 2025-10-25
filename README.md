# BrainstormApp - Voice-to-Action Planner

## 🎯 Overview

BrainstormApp is a minimal, powerful iOS app that turns your spoken ideas into actionable plans with AI. Simply tap to record, and watch as your thoughts transform into organized steps with due dates.

## ✨ Features

- **One-Tap Recording**: Single button to capture your brainstorms
- **AI-Powered Transcription**: Uses OpenAI Whisper for accurate voice-to-text
- **Smart Plan Generation**: GPT-4 creates titles, summaries, and actionable steps
- **Offline Storage**: All data saved locally with Core Data
- **Progress Tracking**: Check off completed steps and monitor progress
- **Clean UI**: Minimal, intuitive interface built with SwiftUI
- **Due Dates**: Automatic scheduling for each action step

## 🚀 Setup Instructions

### Prerequisites

1. **Mac with Xcode**: Version 15.0 or later
2. **Apple Developer Account**: Free or paid ($99/year for App Store)
3. **OpenAI API Key**: Get one at https://platform.openai.com/api-keys

### Step 1: Create Xcode Project

1. Open Xcode
2. Select "Create a new Xcode project"
3. Choose "iOS" → "App"
4. Configure:
   - Product Name: `BrainstormApp`
   - Team: Select your Apple Developer account
   - Organization Identifier: `com.yourname` (use your own)
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **Core Data** (CHECK THIS BOX!)
   - Include Tests: Optional

5. Click "Next" and save the project

### Step 2: Add Source Files

1. In Xcode, delete the default `ContentView.swift` file
2. Add all the Swift files from this package:
   - Right-click on the project folder → "Add Files to BrainstormApp"
   - Select all `.swift` files
   - Make sure "Copy items if needed" is checked

**Files to add:**
- `BrainstormApp.swift`
- `ContentView.swift`
- `IdeaDetailView.swift`
- `AudioRecorderManager.swift`
- `AIProcessor.swift`
- `DataModel.swift`
- `Persistence.swift`

### Step 3: Create Core Data Model

1. In Xcode, select File → New → File
2. Choose "Data Model" (under Core Data section)
3. Name it: `BrainstormModel`
4. Click "Create"

Now add the entities:

**Entity 1: Idea**
1. Click "+" to add entity, name it `Idea`
2. Add Attributes (click "+" under Attributes):
   - `id`: Type = UUID
   - `createdAt`: Type = Date
   - `transcript`: Type = String (optional ✓)
   - `title`: Type = String (optional ✓)
   - `summary`: Type = String (optional ✓)
3. Add Relationship:
   - Name: `steps`
   - Destination: `ActionStep`
   - Type: To Many
   - Delete Rule: Cascade
   - Inverse: `idea`

**Entity 2: ActionStep**
1. Click "+" to add entity, name it `ActionStep`
2. Add Attributes:
   - `id`: Type = UUID
   - `text`: Type = String (optional ✓)
   - `isCompleted`: Type = Boolean (default value: NO)
   - `order`: Type = Integer 16
   - `dueDate`: Type = Date (optional ✓)
3. Add Relationship:
   - Name: `idea`
   - Destination: `Idea`
   - Type: To One
   - Delete Rule: Nullify
   - Inverse: `steps`

4. **Important**: For both entities, go to the Data Model Inspector (right panel) and check "Codegen: Class Definition"

### Step 4: Configure Info.plist

1. Select `Info.plist` in the project navigator
2. Add the microphone permission:
   - Click "+" to add a new row
   - Key: `Privacy - Microphone Usage Description`
   - Value: `This app needs microphone access to record your brainstorming ideas.`

### Step 5: Add OpenAI API Key

1. Open `AIProcessor.swift`
2. Find the line:
   ```swift
   private let apiKey = "YOUR_OPENAI_API_KEY_HERE"
   ```
3. Replace with your actual API key:
   ```swift
   private let apiKey = "sk-proj-..." // Your real key
   ```

**Get your API key:**
- Go to https://platform.openai.com/api-keys
- Sign in or create an account
- Click "Create new secret key"
- Copy the key (starts with `sk-`)
- **Important**: Add billing information at https://platform.openai.com/account/billing

**Cost Estimate:**
- Whisper API: ~$0.006 per minute of audio
- GPT-4 API: ~$0.03 per request
- Example: 100 brainstorms = ~$3-4 total

### Step 6: Test in Simulator

1. Select a simulator (iPhone 15 Pro recommended)
2. Click the "Play" button (▶️) or press Cmd+R
3. Grant microphone permission when prompted
4. Test the recording feature!

**Note**: The simulator can record audio using your Mac's microphone.

### Step 7: Test on Physical Device

1. Connect your iPhone via USB
2. In Xcode, select your device from the device dropdown
3. If this is your first time:
   - Go to Settings → General → VPN & Device Management
   - Trust your developer certificate
4. Click Run (▶️)
5. The app will install on your device!

## 📱 App Store Submission

### Prepare Your App

1. **Create App Icons**:
   - You need icons in sizes: 1024x1024 (App Store), 180x180, 120x120, 87x87, 80x80, 60x60, 58x58, 40x40
   - Use a tool like https://appicon.co to generate all sizes
   - In Xcode: Assets.xcassets → AppIcon → Drag icons into slots

2. **Create Launch Screen**:
   - In Xcode, edit `LaunchScreen.storyboard`
   - Add your app logo or name
   - Keep it simple and clean

3. **Set App Version**:
   - Select project → Target "BrainstormApp" → General
   - Version: `1.0`
   - Build: `1`

4. **Choose Team**:
   - Under "Signing & Capabilities"
   - Select your Apple Developer account
   - Xcode will handle provisioning profiles

### Create App Store Listing

1. Go to https://appstoreconnect.apple.com
2. Click "My Apps" → "+" → "New App"
3. Fill in:
   - **Platform**: iOS
   - **Name**: BrainstormApp (or your chosen name)
   - **Primary Language**: English
   - **Bundle ID**: Select the one Xcode created
   - **SKU**: Can be anything (e.g., "brainstorm-app-001")
   - **User Access**: Full Access

4. Add App Information:
   - **Privacy Policy URL**: Required (you can use a generator like https://app-privacy-policy-generator.firebaseapp.com/)
   - **Category**: Productivity
   - **Age Rating**: 4+

5. Prepare Screenshots (Required):
   - iPhone 6.7" display (iPhone 15 Pro Max): 2796 x 1290 pixels
   - iPhone 6.5" display (iPhone 11 Pro Max): 2688 x 1242 pixels
   
   Take screenshots:
   - Run app in simulator
   - Cmd+S to capture screenshots
   - Use Preview or Photoshop to resize to required dimensions

6. Write Description:
   ```
   Turn your thoughts into action with BrainstormApp!

   Simply tap the record button, speak your idea, and watch as AI transforms your brainstorm into:
   ✓ A clear, focused title
   ✓ A helpful summary
   ✓ Actionable steps with due dates
   ✓ Progress tracking with checkboxes

   Perfect for:
   • Project planning
   • Goal setting
   • Creative brainstorming
   • Organizing thoughts on the go

   Features:
   • One-tap voice recording
   • AI-powered transcription
   • Smart action plan generation
   • Offline storage
   • Clean, minimal design
   • Progress tracking

   Never lose another great idea. BrainstormApp makes it easy to turn inspiration into accomplishment.
   ```

### Build and Upload

1. In Xcode: Product → Archive
2. Wait for archive to complete
3. In the Archives window, click "Distribute App"
4. Choose "App Store Connect"
5. Click "Upload"
6. Follow the prompts (should take 5-10 minutes)

### Submit for Review

1. In App Store Connect, refresh your app page
2. Under "Build", select the build you just uploaded (may take 10-20 minutes to process)
3. Fill in all required information:
   - Screenshots
   - Description  
   - Keywords: brainstorm, ideas, voice notes, AI, productivity
   - Support URL
   - Marketing URL (optional)

4. Set Pricing: Free (or choose paid)

5. Click "Submit for Review"

**Review Timeline**: Usually 24-48 hours

## 🔧 Troubleshooting

### Build Errors

**"Cannot find 'Idea' in scope"**
- Make sure Core Data model is named exactly `BrainstormModel`
- Check that Codegen is set to "Class Definition" for both entities

**"Module 'CoreData' not found"**
- Clean build folder: Product → Clean Build Folder (Cmd+Shift+K)
- Restart Xcode

**Signing errors**
- Select your project → Signing & Capabilities
- Ensure "Automatically manage signing" is checked
- Select your Apple ID under "Team"

### Runtime Issues

**"Microphone not working"**
- Check Info.plist has `NSMicrophoneUsageDescription`
- Delete app and reinstall to re-trigger permission prompt

**"API call failed"**
- Verify your OpenAI API key is correct
- Check you have billing enabled on OpenAI account
- Try the key in their playground: https://platform.openai.com/playground

**Core Data crash**
- Delete app from simulator/device
- Reinstall (this clears corrupt database)

## 💰 Cost Breakdown

**Development**: Free
**Apple Developer Account**: $99/year (required for App Store)
**OpenAI API**:
- Pay-as-you-go
- ~$0.006 per minute of transcription
- ~$0.03 per plan generation
- Example: 100 ideas = ~$3-4

**Total first year**: ~$102-106

## 🎨 Customization Ideas

Want to make it your own? Here are some easy customizations:

1. **Change Colors**: In `ContentView.swift`, replace `.blue` with `.purple`, `.green`, etc.

2. **Different AI Model**: In `AIProcessor.swift`, change `"gpt-4"` to `"gpt-3.5-turbo"` (cheaper, faster)

3. **More/Fewer Steps**: Edit the prompt in `AIProcessor.swift` to request different number of steps

4. **Custom Due Dates**: Modify the `daysFromNow` logic to suit your planning style

## 📚 Learning Resources

Since you're new to coding, here are helpful resources:

- **Swift**: https://docs.swift.org/swift-book/
- **SwiftUI**: https://developer.apple.com/tutorials/swiftui
- **Core Data**: https://developer.apple.com/documentation/coredata
- **OpenAI API**: https://platform.openai.com/docs

## 🐛 Common Questions

**Q: Do I need to pay for the OpenAI API?**
A: Yes, but it's pay-per-use. Add $5-10 credit to start.

**Q: Can users use the app offline?**
A: Recording works offline, but transcription and AI processing require internet. Ideas are stored locally once created.

**Q: How do I update the app later?**
A: Make changes in Xcode, increment the version number, archive, and upload again.

**Q: Can I sell this app?**
A: Yes! You created it. Price it however you want in App Store Connect.

## 📝 Next Steps

1. Complete the setup above
2. Test thoroughly on your device
3. Customize the UI to your taste
4. Prepare App Store materials
5. Submit for review
6. Share with the world!

## ⚠️ Important Security Note

**Never commit your OpenAI API key to public repositories!**

If you plan to share your code:
1. Create a `Config.swift` file with your key
2. Add `Config.swift` to `.gitignore`
3. Use environment variables or a secure config system

## 🎉 Congratulations!

You've built a complete, production-ready iOS app! This is a significant achievement. You now have:

- ✅ A working iOS app
- ✅ AI integration
- ✅ Data persistence
- ✅ A path to the App Store

Good luck with your launch! 🚀

---

**Need Help?**
- Xcode issues: https://developer.apple.com/forums/
- OpenAI API: https://help.openai.com/
- App Store: https://developer.apple.com/support/
