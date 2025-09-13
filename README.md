# CallAI Tracker 📱

An intelligent Flutter app that detects incoming calls from unknown numbers and sends notifications to your configured webhooks (n8n, Zapier, Make.com, etc.).

## 🚀 Features

- **📞 Call Detection** - Monitors incoming calls in real-time
- **🔍 Contact Checking** - Only triggers for unknown/unsaved numbers
- **📡 Webhook Integration** - Sends notifications to your automation workflows
- **💾 Persistent Storage** - Settings and call logs saved locally
- **🔄 Background Service** - Continues monitoring when app is closed
- **📊 Call Logging** - History of all detected unknown calls

## 📦 Installation Options

### Option 1: Download Pre-built APK (Recommended)

1. Go to the [Releases page](../../releases)
2. Download the latest APK for your device:
   - **arm64-v8a** - Modern 64-bit ARM devices (most phones)
   - **armeabi-v7a** - Older 32-bit ARM devices
   - **x86_64** - Intel-based devices/emulators
3. Enable "Install from unknown sources" in Android settings
4. Install the downloaded APK

### Option 2: Build from Source

```bash
# Clone the repository
git clone <your-repo-url>
cd call_ai

# Get dependencies
flutter pub get

# Build APK
flutter build apk --release --split-per-abi
```

## 🔧 Setup Instructions

### 1. Configure Webhook URL

1. Open the app and navigate to **Settings**
2. Enter your webhook URL in the **Webhook Configuration** section
3. Click **"🧪 Test"** to verify connectivity
4. Click **"Save"** to store the configuration

### 2. Enable Call Tracking

1. Go back to the **Dashboard**
2. Toggle **"Tracking Status"** to **ON**
3. Enable **"Background Service"** for continuous monitoring
4. Grant necessary permissions when prompted

### 3. Test the Setup

Use the demo buttons on the dashboard:
- **"Unknown Call"** - Simulates an unknown caller (triggers webhook)
- **"Known Contact"** - Simulates a saved contact (no webhook)

## 📡 Webhook Payload

The app sends a simple JSON payload to your configured webhook:

```json
{
  "mobile_number": "+1234567890",
  "date_time": "2025-01-13T10:30:45.123Z"
}
```

## 🔗 Supported Webhook Services

### n8n
```
https://your-n8n-instance.com/webhook/call-tracker
```

### Zapier
```
https://hooks.zapier.com/hooks/catch/XXXXX/YYYYY/
```

### Make.com (Integromat)
```
https://hook.integromat.com/XXXXXXXXXXXXX
```

### Custom HTTP Endpoint
Any URL that accepts POST requests with JSON payload.

## 🛠️ Automated Builds with GitHub Actions

This project includes automated APK building using GitHub Actions. No need to install Android Studio locally!

### Setting Up GitHub Repository

1. **Create a new GitHub repository**
2. **Push this code to your repository:**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/yourusername/call-ai-tracker.git
   git push -u origin main
   ```

3. **Enable GitHub Actions** (should be enabled by default)

### Triggering Builds

#### Method 1: Automatic builds on push
- Every push to `main` branch triggers a build
- APK artifacts are uploaded and available for download

#### Method 2: Manual build trigger
1. Go to your repository on GitHub
2. Click **"Actions"** tab
3. Select **"Build Android APK"** workflow
4. Click **"Run workflow"** button

#### Method 3: Release builds
1. Create a new tag: `git tag v1.0.0`
2. Push the tag: `git push origin v1.0.0`
3. This triggers the release workflow and creates a GitHub release with APK files

### Downloading Built APKs

#### From Workflow Artifacts:
1. Go to **Actions** tab in your GitHub repository
2. Click on a completed workflow run
3. Download the **"release-apk"** artifact
4. Extract the ZIP file to get your APK

#### From Releases:
1. Go to **Releases** tab in your GitHub repository
2. Download APK files directly from the latest release

## 📂 Project Structure

```
call_ai/
├── .github/
│   └── workflows/
│       ├── build-apk.yml      # Basic APK build workflow
│       └── release.yml        # Advanced release workflow
├── lib/
│   └── main.dart              # Main Flutter application
├── android/                   # Android-specific configuration
├── pubspec.yaml              # Flutter dependencies
└── README.md                 # This file
```

## 🔧 GitHub Actions Workflows

### `build-apk.yml` - Basic Build
- Triggers on every push to main
- Builds release APK
- Uploads as artifact
- Creates GitHub release

### `release.yml` - Advanced Build
- Triggers on version tags (v*)
- Builds multiple architectures
- Creates comprehensive releases
- Includes detailed release notes

## 📱 Permissions Required

- **PHONE** - To detect incoming calls
- **CONTACTS** - To check if caller is known
- **INTERNET** - To send webhook notifications

## 🐛 Troubleshooting

### Webhook Test Fails
- Verify URL is accessible and accepts POST requests
- Check for CORS issues with external services
- Ensure webhook service is running

### Call Detection Not Working
- Grant all required permissions
- Enable background app refresh
- Disable battery optimization for the app

### Build Failures
- Check GitHub Actions logs for detailed error messages
- Ensure all dependencies are properly specified
- Verify Flutter and Android SDK versions

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature-name`
3. Make your changes and commit: `git commit -m "Add feature"`
4. Push to your fork: `git push origin feature-name`
5. Create a Pull Request

## 📄 License

This project is open source. Feel free to use, modify, and distribute according to your needs.

## 🆘 Support

If you encounter issues:
1. Check the [Issues](../../issues) page
2. Create a new issue with detailed description
3. Include app logs and error messages

---

**Happy Call Tracking! 📞→📡→🎯**