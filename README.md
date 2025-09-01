# Flutter Django Media Assessment 

A full-stack media management application built with Flutter (mobile) and Django (backend), featuring user authentication, media upload/download, and real-time progress tracking.

## 🚀 Features

### 🔐 Authentication & User Management
- **User Registration & Login**: Secure JWT-based authentication
- **Profile Management**: Update profile pictures
- **Session Management**: Automatic token refresh and logout on expiration
- **Secure Storage**: Encrypted storage for sensitive data

### 📱 Media Management
- **Multi-Format Support**: Images (JPG, PNG, GIF), Videos (MP4, WebM, MOV), Audio (MP3, M4A, WAV)
- **File Upload**: gallery picker, camera capture
- **Real-time Progress**: Live upload progress with percentage tracking
- **Media Grid**: Responsive grid layout with search and filtering
- **File Size Limits**: Configurable limits (currently 10MB for all types)

### 🎥 Media Playback
- **Image Viewer**: Full-screen photo viewing with zoom capabilities
- **Video Player**: Native video playback with custom controls
- **Audio Player**: Audio playback  
- **Thumbnail Generation**: Automatic video thumbnails for grid display

### 📱 Mobile Features
- **Cross-Platform**: iOS and Android support
- **Permissions**: Camera, microphone, and storage access
- **Offline Support**: Local caching and offline media access

### 🏗️ Architecture
- **Clean Architecture**: Separation of concerns with BLoC pattern
- **State Management**: Flutter BLoC for reactive UI updates
- **Error Handling**: Comprehensive error handling and user feedback

## 🛠️ Tech Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.7+
- **State Management**: flutter_bloc
- **HTTP Client**: Dio + Retrofit
- **Media**: video_player, just_audio, image_picker
- **Storage**: flutter_secure_storage

### Backend (Django)
- **Framework**: Django 4.2+
- **API**: Django REST Framework
- **Authentication**: JWT tokens
- **Database**: SQLite (development), PostgreSQL (production env)
- **File Storage**: Local file system 
- **Middleware**: Custom video streaming support

## 📋 Prerequisites

- **Flutter SDK**: 3.7.0 or higher
- **Dart SDK**: 3.0.0 or higher
- **Python**: 3.11 or higher
- **Docker**: For containerized development
- **Git**: Version control

## 🚀 Quick Start

### 1. Clone the Repository
```bash
cd flutter-django-media-starter
```

### 2. Docker Setup (Recommended)
```bash
docker compose up --build
```

### 3. Backend Setup for LOCAL RUN
```bash
cd services/backend_server
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
export DATABASE_URL="sqlite:///db.sqlite3" && python manage.py runserver 0.0.0.0:8001
```

### 4. Authentication Server Setup for LOCAL RUN
```bash
cd services/auth_server
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
export DATABASE_URL="sqlite:///db.sqlite3" && python manage.py runserver 0.0.0.0:8000
```

### 5. Mobile App Setup
```bash
cd mobile
flutter pub get
flutter packages pub run build_runner build
flutter run
```

## 🏗️ Project Structure

```
flutter-django-media-starter/
├── services/
│   ├── auth_server/          # Authentication service
│   │   ├── users/            # User management
│   │   ├── settings.py       # Django settings
│   │   └── requirements.txt  # Python dependencies
│   └── backend_server/       # Media API service
│       ├── media_api/        # Media endpoints
│       ├── settings.py       # Django settings
│       └── requirements.txt  # Python dependencies
├── mobile/                   # Flutter application
│   ├── lib/
│   │   ├── core/            # Core utilities and services
│   │   ├── features/        # Feature modules
│   │   │   ├── auth/        # Authentication
│   │   │   ├── home/        # Home screen and media grid
│   │   │   └── media/       # Media handling
│   │   └── shared/          # Shared widgets and themes
│   ├── android/             # Android-specific code
│   ├── ios/                 # iOS-specific code
│   └── pubspec.yaml         # Flutter dependencies
├── infra/                   # Infrastructure configuration
│   ├── nginx/               # Nginx configuration
│   └── scripts/             # Deployment scripts
├── docs/                    # Documentation
└── docker-compose.yml       # Docker configuration
```

 

#### API Documentation
- Backend API: `http://localhost:8001/api/docs/`
- Auth API: `http://localhost:8000/api/docs/`

### Mobile Development

#### Code Generation
```bash
cd mobile
flutter packages pub run build_runner build
```


#### Building
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

 
## 📸 Screenshots & Demo

### 📱 App Screenshots

#### Authentication & User Management
<div align="center">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/login.png" width="250" alt="Login Screen">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/signup.png" width="250" alt="Registration Screen">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/sidebarpp.png" width="250" alt="Profile Screen">
</div>

#### Main App Interface
<div align="center">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/home.png" width="250" alt="Home Screen">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/upload.png" width="250" alt="Media Upload">
</div>

#### Media Viewing & Playback
<div align="center">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/photview.png" width="250" alt="Media Viewer">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/videoplayer.png" width="250" alt="Video Player">
  <img src="https://raw.githubusercontent.com/mohyezid/Full-Stack-Media-APP-Assessment/refs/heads/main/screenshot/recording.png" width="250" alt="Recording Screen">
</div>

**Features showcased across screens:**
- **Authentication**: Secure login and registration flows
- **Media Management**: Upload, view, and organize media files
- **User Profile**: Personal information and avatar management
- **Responsive Design**: Adaptive layouts for different screen sizes
- **Modern UI**: Clean Material Design 3 interface with smooth animations
- **Search & Filter**: Easy media discovery and organization
- **Real-time Updates**: Live progress tracking and status updates  

### 🎥 Demo & Documentation

**📚 API Documentation**: [Flutter Django Server Documentation](https://flutter-django-server-documentation.netlify.app/)
Complete API documentation for authentication and media management services.

**🎬 App Walkthrough Video**: [Awesome Screenshot Demo](https://www.awesomescreenshot.com/video/43728829?key=78b5acc606adc2d0d4f17ab7235c8cd0)
Video demonstration showcasing the app's features and user interface.

**Best**
