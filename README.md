# YTM App

YouTube Music Downloader - Flutter 크로스플랫폼 앱

## 목차

- [개요](#개요)
- [스크린샷](#스크린샷)
- [기능](#기능)
- [기술 스택](#기술-스택)
- [프로젝트 구조](#프로젝트-구조)
- [설치 및 실행](#설치-및-실행)
- [빌드](#빌드)
- [아키텍처](#아키텍처)
- [프로덕션 배포 가이드](#프로덕션-배포-가이드)

---

## 개요

YTM App은 YouTube 영상을 고품질 MP3로 다운로드하는 크로스플랫폼 모바일 앱입니다.

### 지원 플랫폼

| 플랫폼 | 지원 | 배포 방식 |
|--------|:----:|----------|
| Android | ✅ | APK 다운로드, GitHub Releases |
| iOS | ✅ | TestFlight, 웹앱 |
| Web | ✅ | PWA |

---

## 스크린샷

```
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│     🏠 Home     │  │   ⬇️ Downloads  │  │    🎵 Player    │
├─────────────────┤  ├─────────────────┤  ├─────────────────┤
│                 │  │                 │  │                 │
│  [🔗 URL 입력]  │  │  ▶ Track 1      │  │    ┌───────┐    │
│                 │  │    ████░░ 70%   │  │    │ Album │    │
│  [🔍 검색...]   │  │                 │  │    │  Art  │    │
│                 │  │  ✓ Track 2      │  │    └───────┘    │
│  ─────────────  │  │    완료됨       │  │                 │
│  Recent:        │  │                 │  │  Track Title    │
│  • Stronger     │  │  ▶ Track 3      │  │  Artist Name    │
│  • Heartless    │  │    ██░░░░ 30%   │  │                 │
│  • Gold Digger  │  │                 │  │  ──●───── 2:30  │
│                 │  │                 │  │  ◀◀  ▶  ▶▶     │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

---

## 기능

### 구현 완료

| 기능 | 설명 | 상태 |
|------|------|:----:|
| 🔗 **URL 다운로드** | YouTube URL 붙여넣기로 즉시 다운로드 | ✅ |
| 🔍 **YouTube 검색** | 앱 내에서 YouTube 검색 | ✅ |
| ⬇️ **다운로드 큐** | 자동 순차 처리, 진행률 표시 | ✅ |
| 🎵 **내장 플레이어** | 다운로드한 음악 바로 재생 | ✅ |
| 📁 **라이브러리** | 다운로드 히스토리 관리 | ✅ |
| ⚙️ **설정** | 음질, 다운로드 경로 설정 | ✅ |
| 💾 **로컬 저장소** | Hive로 오프라인 데이터 저장 | ✅ |

### 프리미엄 기능

| 기능 | Free | Pro |
|------|:----:|:----:|
| 일일 다운로드 | 3개 | 무제한 |
| 음질 | 128kbps | 320kbps |
| 광고 | 있음 | 없음 |
| 플레이리스트 다운로드 | ❌ | ✅ |
| 백그라운드 다운로드 | ❌ | ✅ |

---

## 기술 스택

```
Framework        : Flutter 3.x
Language         : Dart 3.0+
State Management : Riverpod 2.4.9
YouTube API      : youtube_explode_dart 2.2.1
Audio Player     : just_audio 0.9.36 + audio_service 0.18.12
Audio Conversion : ffmpeg_kit_flutter_audio 6.0.3
Local Storage    : Hive 2.2.3
HTTP Client      : Dio 5.4.0
```

---

## 프로젝트 구조

```
ytm-app/
├── lib/
│   ├── main.dart                           # 앱 진입점, Hive 초기화
│   │
│   ├── core/                               # 핵심 모듈
│   │   ├── api/
│   │   │   └── youtube_api.dart            # YouTube 데이터 조회
│   │   │
│   │   ├── models/
│   │   │   ├── track.dart                  # Track 데이터 모델
│   │   │   └── track.g.dart                # Hive 어댑터 (생성됨)
│   │   │
│   │   ├── providers/                      # 상태 관리
│   │   │   ├── tracks_provider.dart        # 트랙 목록 관리
│   │   │   ├── download_queue_provider.dart # 다운로드 큐 관리
│   │   │   ├── player_provider.dart        # 플레이어 상태
│   │   │   └── settings_provider.dart      # 설정 관리
│   │   │
│   │   └── services/
│   │       ├── download_service.dart       # 다운로드 + FFmpeg 변환
│   │       └── audio_player_service.dart   # just_audio 래퍼
│   │
│   └── features/                           # 기능별 모듈 (UI)
│       ├── home/
│       │   ├── home_screen.dart            # 메인 화면, 4탭 네비게이션
│       │   └── widgets/
│       │       └── recent_downloads.dart   # 최근 다운로드 위젯
│       │
│       ├── search/
│       │   └── search_screen.dart          # YouTube 검색 결과
│       │
│       ├── download/
│       │   └── download_screen.dart        # 다운로드 큐 화면
│       │
│       ├── player/
│       │   └── player_screen.dart          # 음악 플레이어
│       │
│       └── settings/
│           └── settings_screen.dart        # 설정 화면
│
├── assets/                                 # 에셋 파일
│   ├── images/
│   └── fonts/
│
├── pubspec.yaml                            # 의존성 정의
└── README.md
```

**코드 통계**: 16개 Dart 파일, 약 2,500 라인

---

## 설치 및 실행

### 사전 요구사항

- Flutter SDK 3.0+
- Dart SDK 3.0+
- Android Studio / Xcode

### 설치

```bash
# 1. 저장소 클론
git clone https://github.com/shinjadong/ytm-app.git
cd ytm-app

# 2. 의존성 설치
flutter pub get

# 3. Hive 어댑터 생성 (선택 - 이미 포함됨)
flutter pub run build_runner build --delete-conflicting-outputs

# 4. 실행
flutter run
```

---

## 빌드

### Android APK

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APKs (용량 최적화)
flutter build apk --split-per-abi
```

**출력 경로:** `build/app/outputs/flutter-apk/`

### Android App Bundle (Play Store용)

```bash
flutter build appbundle --release
```

### iOS

```bash
# 시뮬레이터용
flutter build ios --debug

# TestFlight/App Store용 (Mac 필요)
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

---

## 아키텍처

### 레이어 구조

```
┌─────────────────────────────────────────────────────────────┐
│                         UI Layer                             │
│  (HomeScreen, SearchScreen, DownloadScreen, PlayerScreen)   │
└─────────────────────────────┬───────────────────────────────┘
                              │ ref.watch() / ref.read()
┌─────────────────────────────▼───────────────────────────────┐
│                    State Management                          │
│  TracksProvider, DownloadQueueProvider, PlayerProvider,     │
│                    SettingsProvider                          │
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                     Service Layer                            │
│   YouTubeApi, DownloadService, AudioPlayerService           │
└─────────────────────────────┬───────────────────────────────┘
                              │
┌─────────────────────────────▼───────────────────────────────┐
│                      Data Layer                              │
│   youtube_explode_dart, Hive, just_audio, FFmpeg            │
└─────────────────────────────────────────────────────────────┘
```

### Provider 구조

```dart
// 트랙 저장소
final tracksProvider = StateNotifierProvider<TracksNotifier, List<Track>>();
final completedTracksProvider = Provider<List<Track>>();

// 다운로드 큐
final downloadQueueProvider = StateNotifierProvider<DownloadQueueNotifier, DownloadQueueState>();
final currentDownloadProvider = Provider<Track?>();
final isDownloadingProvider = Provider<bool>();

// 플레이어
final playerProvider = StateNotifierProvider<PlayerNotifier, PlayerState>();
final currentTrackProvider = Provider<Track?>();
final isPlayingProvider = Provider<bool>();

// 설정
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>();
final audioQualityProvider = Provider<int>();
final isProProvider = Provider<bool>();
```

### 다운로드 흐름

```
1. URL 입력 또는 검색 결과 선택
   │
   ▼
2. YouTubeApi.getVideoInfo() → Track 생성
   │
   ▼
3. DownloadQueueNotifier.addToQueue(track)
   │
   ▼
4. DownloadService.downloadAndConvert()
   ├── YouTube 스트림 다운로드 (70%)
   └── FFmpeg MP3 변환 (30%)
   │
   ▼
5. TracksNotifier.addTrack(completedTrack)
   │
   ▼
6. Hive 영구 저장
```

---

## 프로덕션 배포 가이드

### 프로덕션 완성을 위한 추가 작업

| 카테고리 | 작업 | 환경 | 우선순위 |
|----------|------|------|:--------:|
| **Android 네이티브** | android/app/build.gradle 설정, 서명 키 생성 | Android Studio | 🔴 |
| **iOS 네이티브** | ios/Runner 설정, Provisioning Profile | Xcode (Mac) | 🔴 |
| **권한 설정** | 저장소 접근, 인터넷 권한 매니페스트 | Android Studio | 🔴 |
| **인앱 결제** | RevenueCat 또는 in_app_purchase 연동 | Flutter | 🟡 |
| **광고** | Google AdMob 연동 | Flutter | 🟡 |
| **Analytics** | Firebase Analytics 연동 | Flutter | 🟡 |
| **Crash Reporting** | Firebase Crashlytics 연동 | Flutter | 🟡 |
| **백그라운드 처리** | audio_service 백그라운드 핸들러 | Flutter | 🟡 |
| **딥링크** | YouTube URL 공유 처리 | Flutter | 🟢 |
| **테스트** | 유닛 테스트, 위젯 테스트 작성 | Flutter | 🟢 |

### Android 배포 설정

```bash
# 1. 키스토어 생성
keytool -genkey -v -keystore ~/ytm-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ytm

# 2. android/key.properties 생성
storePassword=<password>
keyPassword=<password>
keyAlias=ytm
storeFile=/path/to/ytm-release-key.jks

# 3. Release 빌드
flutter build apk --release
```

### iOS 배포 (Mac 필요)

1. Apple Developer 계정 생성 ($99/년)
2. Xcode에서 Bundle Identifier 설정
3. Provisioning Profile 생성
4. TestFlight 업로드

### 권장 개발 환경

| 작업 | 권장 환경 |
|------|----------|
| 코드 작성/리팩토링 | Claude Code (현재 환경) |
| Android 빌드/테스트 | Android Studio + 에뮬레이터 |
| iOS 빌드/테스트 | Xcode + 시뮬레이터 (Mac) |
| 실기기 테스트 | USB 연결된 기기 |

### Claude Code에서 지시할 수 있는 작업

```
"pubspec.yaml에 firebase_analytics 추가해줘"
"권한 요청 로직 구현해줘"
"다운로드 실패 시 재시도 로직 추가해줘"
"플레이리스트 다운로드 기능 구현해줘"
"Settings에서 다운로드 경로 선택 기능 추가해줘"
```

---

## 테스트

```bash
# 유닛 테스트
flutter test

# 통합 테스트
flutter test integration_test/

# 커버리지
flutter test --coverage
```

---

## 라이선스

Proprietary - All rights reserved

---

## 관련 저장소

- **Backend (FastAPI)**: [ytm-backend](https://github.com/shinjadong/ytm-backend)
- **Shell Script**: [ytm](https://github.com/shinjadong/ytm)
