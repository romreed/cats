# Cats Offline

A Flutter application that downloads and displays a unique random cat image daily. The app stores images locally for offline access and maintains a complete history of all daily cats.

## Features

- Daily Cat Delivery: Automatically fetches a new random cat image every day
- Uniqueness Guarantee: MD5 hash-based deduplication ensures no duplicate cats
- History View: Browse all previously downloaded cats with dates and timestamps
- Background Sync: Automatic background tasks check for new daily cats
- Smart Caching: Images are cached locally with file system storage

## Requirements
- Flutter: Channel stable, 3.35.4
- Dart SDK: >=3.0.0 <4.0.0
- Platforms: iOS, Android

## Main Dependencies

### Core
- `flutter_bloc`  - state management using BLoC pattern
- `get_it`  - dependency injection
- `go_router`  - routing

### Networking & API
- `dio` - HTTP client for API requests
- `retrofit` - type-safe API client generator
- `cached_network_image` - Image caching

### Storage
- `shared_preferences` - key-value storage for metadata
- `path_provider` - file system path access

### Background Tasks
- `workmanager` - background task scheduling

### Utilities
- `crypto` - md5 hashing for image deduplication
- `uuid` - unique identifier generation
- `logger` - logging

## How It Works

### 1. Daily Cat Fetching
The app fetches a new cat image once per day from the [CATAAS API](https://cataas.com):

### 2. Uniqueness Check
Each downloaded image is checked for uniqueness using MD5 hashing:
1. Download cat image from API
2. Calculate MD5 hash of image bytes
3. Check if hash exists in history
4. If duplicate found, delete file and retry
5. If unique, save cat with metadata
[load_day_cat.mov](images/load_day_cat.mov)

### 3. Local Storage
Images and metadata are stored locally:

- Images: Saved to app documents directory (`/cats/` folder)
- Metadata: Stored in SharedPreferences as JSON
  - Cat ID (UUID)
  - Image hash (MD5)
  - Local file path
  - Saved date/time

### 4. Background Tasks
Background worker checks for new cats every 15 minutes.
![background_working.png](images/background_working.png)

## Commands to generate .g.dart files
    flutter pub run build_runner build --delete-conflicting-outputs
    flutter pub run build_runner clean

### Offline-First Approach
All images are stored locally:

1. Check if cat for today exists in local storage
2. If yes, load from local file system
3. If no, download from API and save locally
4. Display image even without internet connection
