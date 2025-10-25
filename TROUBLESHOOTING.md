# Troubleshooting Guide

## 🔧 Common Issues & Solutions

### Build/Compilation Errors

#### ❌ "Cannot find 'Idea' in scope"
**Problem**: Core Data entities not generated

**Solutions**:
1. Check Core Data model is named exactly `BrainstormModel.xcdatamodeld`
2. Open the model file and verify entities exist
3. For both entities, check Data Model Inspector → Codegen: "Class Definition"
4. Clean build: Product → Clean Build Folder (Cmd+Shift+K)
5. Restart Xcode
6. Build again

#### ❌ "Use of undeclared type 'Idea'" or "'ActionStep'"
**Problem**: Core Data classes not being generated

**Solutions**:
1. Select `BrainstormModel.xcdatamodeld`
2. Click on `Idea` entity
3. In right panel (Data Model Inspector), set:
   - Module: "Current Product Module"
   - Codegen: "Class Definition"
4. Repeat for `ActionStep` entity
5. Clean and rebuild

#### ❌ "No such module 'CoreData'"
**Problem**: Build system issue

**Solutions**:
1. Clean build folder (Cmd+Shift+K)
2. Delete derived data:
   - Xcode → Settings → Locations
   - Click arrow next to Derived Data path
   - Delete the folder for your app
3. Restart Xcode
4. Open project and build

#### ❌ "Multiple commands produce..."
**Problem**: Duplicate files in build phases

**Solutions**:
1. Select project → Target → Build Phases
2. Check "Compile Sources" section
3. Remove any duplicate entries
4. Clean and rebuild

### Runtime Errors

#### ❌ App crashes on launch
**Problem**: Core Data model mismatch

**Solutions**:
1. Delete app from simulator/device
2. In Xcode: Product → Clean Build Folder
3. Reinstall app
4. If still crashing, check Console for error message
5. Verify entity names match exactly in code and model

#### ❌ "The model used to open the store is incompatible with the one used to create the store"
**Problem**: Changed Core Data model after data was saved

**Solutions**:
1. **Quick fix**: Delete app and reinstall (loses all data)
2. **Production fix**: Need to create a Core Data migration
   - This is advanced; for now, delete and reinstall
3. In simulator: Device → Erase All Content and Settings

### Recording Issues

#### ❌ Record button doesn't work
**Problem**: Missing microphone permission

**Solutions**:
1. Check `Info.plist` has this key:
   ```
   Privacy - Microphone Usage Description
   ```
2. If missing, add it with value:
   ```
   This app needs microphone access to record your brainstorming ideas.
   ```
3. Delete app
4. Reinstall
5. Grant permission when prompted

#### ❌ "Microphone access denied"
**Problem**: User denied permission

**Solutions**:
1. On iOS device:
   - Settings → Privacy & Security → Microphone
   - Enable for BrainstormApp
2. In simulator:
   - Device → Erase All Content and Settings
   - Reinstall app
   - Grant permission

#### ❌ No audio captured (silent recording)
**Problem**: Simulator microphone or Mac microphone issue

**Solutions**:
1. Check Mac microphone works:
   - Open QuickTime Player
   - File → New Audio Recording
   - Test if it records
2. In Xcode simulator:
   - I/O → Audio Input → Select your Mac's microphone
3. Grant microphone access to Xcode:
   - Mac System Settings → Privacy & Security → Microphone
   - Enable for Xcode

#### ❌ Audio file not found after recording
**Problem**: File path or permissions issue

**Solutions**:
1. Check `AudioRecorderManager.swift` code
2. Verify `getDocumentsDirectory()` returns valid path
3. Add debug print to see file path:
   ```swift
   print("Recording to: \(audioFilename)")
   ```
4. Check if file exists after recording

### API Issues

#### ❌ "API call failed" or "Failed to transcribe audio"
**Problem**: OpenAI API key or network issue

**Solutions**:
1. Verify API key in `AIProcessor.swift` is correct
   - Should start with `sk-`
   - Copy it fresh from OpenAI dashboard
2. Check billing enabled on OpenAI account:
   - Go to https://platform.openai.com/account/billing
   - Add payment method
   - Add at least $5 credit
3. Test your API key:
   - Go to https://platform.openai.com/playground
   - Try a simple request
   - If it works there, issue is in app code
4. Check internet connection on device
5. Check OpenAI status: https://status.openai.com/

#### ❌ "Rate limit exceeded"
**Problem**: Too many requests to OpenAI

**Solutions**:
1. Wait a few minutes and try again
2. Upgrade your OpenAI plan if needed
3. For development, add delays between tests

#### ❌ "Invalid API key"
**Problem**: Wrong or expired key

**Solutions**:
1. Generate new API key at https://platform.openai.com/api-keys
2. Copy the entire key (they're long!)
3. Replace in `AIProcessor.swift`:
   ```swift
   private let apiKey = "sk-proj-..."  // Your new key here
   ```
4. Make sure no extra spaces or quotes

#### ❌ "Model not found" or "Model access denied"
**Problem**: Model permissions or availability

**Solutions**:
1. Whisper should work for all accounts
2. For GPT-4: Need upgraded OpenAI account
   - If you don't have access, change to `gpt-3.5-turbo` in `AIProcessor.swift`
   ```swift
   "model": "gpt-3.5-turbo"  // Instead of gpt-4
   ```
3. Check your model access at https://platform.openai.com/account/limits

### UI/Display Issues

#### ❌ Ideas don't appear in list after recording
**Problem**: Core Data not saving or fetching

**Solutions**:
1. Check Console for errors
2. Add breakpoint in `saveIdea` function
3. Verify `viewContext.save()` succeeds
4. Check @FetchRequest in ContentView
5. Try pulling down to refresh (if implemented)

#### ❌ Empty state shows even with ideas
**Problem**: Fetch request not working

**Solutions**:
1. Check `@FetchRequest` configuration in ContentView
2. Verify entity name is exactly "Idea"
3. Clean and rebuild
4. Delete app and reinstall

#### ❌ Progress bar not updating
**Problem**: Core Data observer not triggering

**Solutions**:
1. Make sure using `@ObservedObject` for idea in IdeaCard
2. Verify saving changes to Core Data:
   ```swift
   try? viewContext.save()
   ```
3. Check that ActionStep has correct relationship to Idea

#### ❌ Checkboxes don't work
**Problem**: Core Data not saving state

**Solutions**:
1. In `toggleCompleted()`, ensure you call:
   ```swift
   try? viewContext.save()
   ```
2. Check that `isCompleted` attribute exists in Core Data model
3. Verify it's type Boolean, not String

### Signing/Certificate Issues

#### ❌ "Failed to code sign"
**Problem**: Signing configuration

**Solutions**:
1. Select project → Target → Signing & Capabilities
2. Check "Automatically manage signing"
3. Select your Team (Apple ID)
4. If no team, add account:
   - Xcode → Settings → Accounts
   - Click "+" to add Apple ID
5. Clean and rebuild

#### ❌ "Provisioning profile doesn't match"
**Problem**: Team or bundle ID mismatch

**Solutions**:
1. Change Bundle Identifier to something unique:
   - Format: `com.yourname.BrainstormApp`
2. Make sure Team is selected
3. Let Xcode regenerate provisioning profile

#### ❌ "Untrusted developer" on device
**Problem**: Need to trust certificate on iPhone

**Solutions**:
1. On iPhone: Settings → General → VPN & Device Management
2. Find your developer certificate
3. Tap "Trust"
4. Try running app again

### App Store Submission Issues

#### ❌ "Missing compliance information"
**Problem**: Export compliance required

**Solutions**:
1. In App Store Connect
2. Go to your app → App Information
3. Scroll to Export Compliance
4. Select "No" for encryption (unless you added it)

#### ❌ "Missing required icon"
**Problem**: Not all icon sizes provided

**Solutions**:
1. Need these sizes: 1024x1024, 180x180, 120x120, 87x87, 80x80, 60x60, 58x58, 40x40
2. Use tool like https://appicon.co to generate all
3. Drag into Assets.xcassets → AppIcon

#### ❌ "Invalid binary"
**Problem**: Build settings incorrect

**Solutions**:
1. Deployment Target should be iOS 16.0 or later
2. Check architecture includes arm64
3. Ensure "Skip Install" is NO for app target

#### ❌ "Missing purpose string"
**Problem**: Need privacy descriptions

**Solutions**:
1. Info.plist must have:
   - `NSMicrophoneUsageDescription`
2. Value should explain why you need permission
3. Clear, user-friendly language

## 🆘 Still Stuck?

### Debug Checklist
- [ ] Clean build folder (Cmd+Shift+K)
- [ ] Restart Xcode
- [ ] Delete app from device/simulator
- [ ] Reinstall app
- [ ] Check Console for error messages
- [ ] Add print statements to debug
- [ ] Check all file names match
- [ ] Verify API keys are correct
- [ ] Test internet connection
- [ ] Check OpenAI billing is active

### Getting Help

1. **Console logs**: Always check Xcode console first
2. **Error messages**: Copy exact error text
3. **Stack Overflow**: Search for your exact error
4. **Apple Developer Forums**: https://developer.apple.com/forums/
5. **OpenAI Community**: https://community.openai.com/

### Creating a Bug Report

Include:
1. Xcode version
2. iOS version
3. Exact error message
4. Steps to reproduce
5. Console output
6. What you've already tried

## 💡 Prevention Tips

### Before Building
- [ ] Double-check all file names
- [ ] Verify Core Data model setup
- [ ] Add API key before testing
- [ ] Grant simulator permissions
- [ ] Test internet connection

### During Development
- [ ] Commit code frequently
- [ ] Test each feature as you build
- [ ] Read error messages carefully
- [ ] Don't skip warnings

### Before Submitting
- [ ] Test on multiple devices
- [ ] Try with poor internet
- [ ] Test all user flows
- [ ] Check all permissions work
- [ ] Verify icons all sizes
- [ ] Proofread app description

## 📞 Emergency Fixes

### App Won't Build At All
```bash
# Nuclear option - reset everything
1. Close Xcode
2. Delete derived data (see above)
3. Delete app from simulator
4. Restart Mac
5. Open project
6. Clean build folder
7. Build
```

### Core Data Won't Work
```swift
// Last resort - recreate model
1. Delete BrainstormModel.xcdatamodeld
2. Create new one with exact same name
3. Recreate entities following setup guide
4. Clean and rebuild
```

### API Completely Broken
```swift
// Test with minimal code
1. Create new Swift file
2. Copy just the API call code
3. Test with simple print statements
4. Verify API key works standalone
5. Once working, integrate back
```

---

**Remember**: Most issues are solved by:
1. Clean build
2. Restart Xcode
3. Delete & reinstall app
4. Check for typos in file/entity names

**You've got this!** 💪
