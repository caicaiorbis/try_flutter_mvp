# Project Assistant Tool - 项目助手工具

## 1. Project Overview

- **Project Name**: project_assistant (项目助手)
- **Project Type**: Flutter Desktop Application (Windows)
- **Core Functionality**: A productivity tool that helps users manage SQL files from SharePoint and local directories, plan their time with year/month/day plans, and organize project information from Teams messages, Outlook emails, and SharePoint files using AI.

## 2. Technology Stack & Choices

### Flutter SDK
- Flutter 3.x stable (Windows Desktop support)
- Dart 3.x

### Key Packages/Dependencies
```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.4.9        # Riverpod for state management

  # File & Directory Handling
  path: ^1.8.3                    # Path manipulation
  path_provider: ^2.1.1           # Platform directories

  # SharePoint & Microsoft 365
  http: ^1.1.0                    # HTTP requests for SharePoint API
  microsoft_graph: ^1.1.0        # Microsoft Graph API client
  sharepoint: ^0.0.1             # SharePoint REST API (or custom implementation)

  # Local Storage
  sqflite_common_ffi: ^2.3.0      # SQLite for desktop
  shared_preferences: ^2.2.2      # Key-value storage

  # Date/Time Management
  table_calendar: ^3.0.9          # Calendar widget
  intl: ^0.18.1                   # Date formatting

  # AI Integration (OpenAI Compatible)
  openai: ^0.0.4                  # OpenAI API client
  http: ^1.1.0                    # For custom AI endpoints

  # UI Components
  data_table_2: ^2.5.8            # Advanced data tables
  flutter_slidable: ^3.0.1        # Slidable list items

  # File Picker
  file_picker: ^6.1.1             # Cross-platform file picker

  # Desktop specific
  desktop_drop: ^0.4.4            # Drag and drop support
  window_manager: ^0.3.7          # Window management

  # Utilities
  uuid: ^4.2.1                    # UUID generation
  collection: ^1.18.0             # Collection utilities
```

### State Management Approach
- **Riverpod** with StateNotifier for complex state
- Separate providers for each module (file processing, time management, project organization)

### Architecture Pattern
- **Clean Architecture** with 3 layers:
  - **Presentation Layer**: UI widgets, screens, state notifiers
  - **Domain Layer**: Entities, use cases, repository interfaces
  - **Data Layer**: Repository implementations, data sources, models

## 3. Feature List

### Module 1: File Processing (文件处理)

#### 1.1 SharePoint Integration
- Input: SharePoint site URL and authentication (OAuth2 or credentials)
- Traverse SharePoint document libraries/folders recursively
- Filter files by SQL extensions (.sql, .SQL)
- Download/copy SQL files to a designated output folder
- Create organized folder structure mirroring source

#### 1.2 Local File Processing
- Input: Local directory path (with folder picker)
- Recursively traverse directory tree
- Identify SQL files by extension and content patterns
- Copy SQL files to output folder with original structure preserved

### Module 2: Time Management (时间管理)

#### 2.1 Yearly Planning
- View and manage annual goals
- 12-month overview grid
- Goal progress tracking

#### 2.2 Monthly Planning
- Monthly calendar view
- Set monthly objectives
- Monthly task list

#### 2.3 Daily Planning
- Daily task input and management
- Time slots for scheduling
- Daily notes/journal

#### 2.4 Timeline View
- Chronological timeline of all plans
- Filter by date range
- Visual timeline representation

### Module 3: Project Information Organization (项目信息整理)

#### 3.1 Teams Message Integration
- Connect to Microsoft Teams via Graph API
- Select specific channels/conversations
- Extract project-related messages

#### 3.2 Outlook Email Integration
- Connect to Outlook via Graph API
- Filter emails by sender, subject, date
- Extract project-related emails

#### 3.3 SharePoint File Integration
- Link SharePoint documents
- Parse file metadata

#### 3.4 AI-Powered Project Identification
- Use OpenAI/compatible API to analyze:
  - Teams messages
  - Outlook emails
  - SharePoint document contents
- Extract and structure project information:
  - Project name
  - Key dates
  - Stakeholders
  - Status
  - Related documents
- Generate structured project summaries

#### 3.5 Project Dashboard
- List of identified projects
- Project detail view
- Related items (emails, messages, files) linking

## 4. UI/UX Design Direction

### Overall Visual Style
- **Material Design 3** with custom color scheme
- Professional, clean, productivity-focused
- Light theme primary (dark mode optional)

### Color Scheme
- Primary: Deep Blue (#1565C0)
- Secondary: Teal (#00897B)
- Surface: White/Light Gray
- Accent: Amber for highlights
- Error: Red (#D32F2F)

### Layout Approach
- **Side Navigation** with 3 main sections:
  1. File Processing (文件处理)
  2. Time Management (时间管理)
  3. Project Organization (项目整理)
- Each section has its own sub-navigation
- Main content area with responsive layout
- Bottom status bar for progress/info

### Typography
- System default fonts for Windows compatibility
- Clear hierarchy: Headlines, titles, body, captions

### Desktop-Specific Considerations
- Minimum window size: 1024x768
- Resizable with responsive breakpoints
- Native window controls
- Keyboard shortcuts for common actions
- Right-click context menus
- Drag and drop file support

## 5. Data Storage

### Local Database (SQLite)
- **Plans Table**: Yearly, monthly, daily plans
- **Projects Table**: AI-identified projects
- **ProjectItems Table**: Linked emails, messages, files
- **Settings Table**: User preferences, API keys

### File Storage
- Output folder for extracted SQL files
- Configuration files in app data directory

## 6. API Integrations

### Microsoft Graph API
- SharePoint access
- Teams messages
- Outlook emails
- OAuth2 authentication flow

### OpenAI/Compatible API
- Chat completion endpoint
- Model: gpt-4 or gpt-3.5-turbo
- Structured output for project extraction

## 7. Build Configuration

### Windows Desktop
- Target: Windows 10/11 (x64)
- Output: Single .exe installer or portable exe
- Code signing: Optional (for distribution)
