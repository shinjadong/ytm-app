# YTM App

YouTube Music Downloader - Cross-platform Flutter application

## Features

- Download YouTube videos as high-quality MP3 (320kbps)
- Embedded metadata and album art
- Built-in audio player
- Download queue management
- Playlist support (Pro)

## Tech Stack

- **Framework:** Flutter 3.x
- **State Management:** Riverpod
- **YouTube Parsing:** youtube_explode_dart
- **Audio Conversion:** FFmpeg Kit
- **Audio Player:** just_audio
- **Local Storage:** Hive

## Project Structure

```
lib/
├── main.dart
├── core/
│   ├── api/           # YouTube API wrapper
│   ├── models/        # Data models
│   ├── services/      # Download, audio services
│   └── utils/         # Helpers
├── features/
│   ├── home/          # Main screen
│   ├── download/      # Download queue
│   ├── player/        # Audio player
│   └── settings/      # App settings
└── shared/
    └── widgets/       # Reusable components
```

## Getting Started

```bash
# Install dependencies
flutter pub get

# Generate Hive adapters
flutter pub run build_runner build

# Run the app
flutter run
```

## Build

```bash
# Android APK
flutter build apk --release

# iOS (requires Mac)
flutter build ios --release
```

## Business Model

- **Free Tier:** 3 downloads/day, ads, 128kbps
- **Pro ($4.99/mo):** Unlimited, no ads, 320kbps
- **Pro Lifetime ($29.99):** All Pro features forever

## License

Proprietary - All rights reserved
