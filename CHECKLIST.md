# BrainstormApp Setup Checklist

## ✅ Before You Start
- [ ] Mac with Xcode 15+ installed
- [ ] Apple Developer account (free or $99/year)
- [ ] OpenAI account with API key
- [ ] Billing enabled on OpenAI account

## 📱 Building the App

### 1. Create Xcode Project
- [ ] Open Xcode
- [ ] Create new iOS App
- [ ] Name it "BrainstormApp"
- [ ] Interface: SwiftUI
- [ ] Language: Swift
- [ ] Storage: **Core Data** (IMPORTANT!)
- [ ] Save project

### 2. Add Files
- [ ] Delete default ContentView.swift
- [ ] Add all 7 Swift files from the package:
  - [ ] BrainstormApp.swift
  - [ ] ContentView.swift
  - [ ] IdeaDetailView.swift
  - [ ] AudioRecorderManager.swift
  - [ ] AIProcessor.swift
  - [ ] DataModel.swift
  - [ ] Persistence.swift

### 3. Create Core Data Model
- [ ] File → New → Data Model
- [ ] Name it "BrainstormModel"
- [ ] Add "Idea" entity with 5 attributes + 1 relationship
- [ ] Add "ActionStep" entity with 5 attributes + 1 relationship
- [ ] Set both to Codegen: "Class Definition"

### 4. Configure Permissions
- [ ] Open Info.plist
- [ ] Add "Privacy - Microphone Usage Description"

### 5. Add API Key
- [ ] Go to https://platform.openai.com/api-keys
- [ ] Create new API key
- [ ] Copy the key (starts with sk-)
- [ ] Open AIProcessor.swift
- [ ] Replace "YOUR_OPENAI_API_KEY_HERE" with your key
- [ ] Add billing on OpenAI (minimum $5 credit)

### 6. Test
- [ ] Select iPhone simulator
- [ ] Click Run (▶️)
- [ ] Grant microphone permission
- [ ] Record a test idea!

### 7. Test on Real Device
- [ ] Connect iPhone via USB
- [ ] Select device in Xcode
- [ ] Click Run
- [ ] Trust certificate on iPhone if needed
- [ ] Test the app!

## 🎨 App Store Submission (Optional)

### 8. Prepare Assets
- [ ] Create app icons (use appicon.co)
- [ ] Add icons to Assets.xcassets
- [ ] Design launch screen
- [ ] Take screenshots (2796x1290 and 2688x1242)

### 9. App Store Connect
- [ ] Go to appstoreconnect.apple.com
- [ ] Create new app
- [ ] Fill in app information
- [ ] Add screenshots
- [ ] Write description
- [ ] Set pricing (free or paid)
- [ ] Create privacy policy

### 10. Build & Upload
- [ ] In Xcode: Product → Archive
- [ ] Distribute App → App Store Connect
- [ ] Upload
- [ ] Wait for processing (10-20 min)

### 11. Submit
- [ ] Select build in App Store Connect
- [ ] Complete all required fields
- [ ] Click "Submit for Review"
- [ ] Wait 24-48 hours

## 🎉 Done!
- [ ] App approved
- [ ] Download from App Store
- [ ] Share with friends!

## 💡 Quick Tips

**If build fails:**
1. Product → Clean Build Folder
2. Restart Xcode
3. Check Core Data model name is exactly "BrainstormModel"

**If recording doesn't work:**
1. Check Info.plist has microphone permission
2. Delete and reinstall app
3. Grant permission when prompted

**If API fails:**
1. Verify API key is correct
2. Check OpenAI billing is active
3. Test key at platform.openai.com/playground

**Costs:**
- Development: FREE
- Apple Developer: $99/year (for App Store only)
- OpenAI: ~$0.04 per idea (pay-as-you-go)
- Total: ~$100/year + usage

---

**You've got this! 🚀**

Need help? Check the full README.md for detailed instructions.
