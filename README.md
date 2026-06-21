# Project Assistant - 项目助手

A Flutter desktop application for Windows that helps you manage SQL files, plan your time, and organize project information.

## Features

### 1. File Processing (文件处理)
- **SharePoint Integration**: Scan SharePoint sites for SQL files
- **Local File Processing**: Scan local directories for SQL files
- Export found SQL files to a designated folder

### 2. Time Management (时间管理)
- **Yearly Planning**: Annual goal setting and tracking
- **Monthly Planning**: Monthly objectives and calendars
- **Daily Planning**: Daily tasks and schedules
- **Timeline View**: Chronological view of all plans

### 3. Project Organization (项目整理)
- Connect to Microsoft Teams, Outlook, and SharePoint
- AI-powered project information extraction
- Link emails, messages, and documents to projects
- Project dashboard with stakeholder tracking

## Requirements

- Flutter SDK 3.0 or higher
- Windows 10/11 (x64)
- Microsoft Graph API credentials (for Teams/Outlook/SharePoint integration)
- OpenAI API key (for AI-powered project extraction)

## Setup

### 1. Install Flutter SDK

```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# Add to PATH
export PATH="$PATH:/path/to/flutter/bin"

# Verify installation
flutter --version
```

### 2. Enable Windows Desktop

```bash
flutter config --enable-windows-desktop
flutter doctor
```

### 3. Install Dependencies

```bash
cd project_assistant
flutter pub get
```

### 4. Configure API Keys

The application stores API keys locally. You'll need to configure:

- **Microsoft Graph API**: For Teams, Outlook, and SharePoint access
  - Register an app at https://portal.azure.com
  - Request appropriate permissions (Chat.Read.All, Mail.Read, Files.Read.All)
  - Obtain an access token via OAuth2

- **OpenAI API**: For AI-powered project information extraction
  - Get API key from https://platform.openai.com
  - Configure in the application settings

### 5. Build for Windows

```bash
# Development build
flutter build windows

# Release build
flutter build windows --release

# Output will be in build/windows/runner/Release/
```

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── core/
│   ├── constants/               # App constants
│   └── theme/                   # App theme
├── data/
│   ├── datasources/             # Data sources (local DB, API)
│   ├── models/                  # Data models
│   └── repositories/            # Repository implementations
├── domain/
│   ├── entities/                # Business entities
│   └── repositories/           # Repository interfaces
└── presentation/
    ├── providers/               # Riverpod providers
    └── screens/                # UI screens
```

## Architecture

This app uses **Clean Architecture** with three layers:

1. **Presentation Layer**: Flutter widgets, screens, and Riverpod providers
2. **Domain Layer**: Business entities and repository interfaces
3. **Data Layer**: Repository implementations, data sources, and models

State management is handled by **Riverpod**.

## License

MIT License
