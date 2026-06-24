# Qwik iOS

Quiz Game iOS app — vertical feed swipe-to-answer + social prediction.

## Tech Stack

- SwiftUI + iOS 17+
- `@Observable` MVVM
- `URLSession` async/await
- Apple Sign In + Keychain JWT
- Core Haptics

## Setup

```bash
xcodegen generate
open Qwik.xcodeproj
```

Build & run on iOS 17+ simulator/device.

## Architecture

```
Qwik/
├── App/          — SwiftUI entry, ContentView
├── Models/       — DTOs, AppState
├── Services/     — ApiService, KeychainService
├── ViewModels/   — Login, Feed, Profile
├── Views/        — FeedView, QuizCardView, LoginView, etc.
│   └── Components/ — CrowdBarView, SwipeGestureView
└── Resources/    — DesignSystem, Assets
```

## Features

- Apple Sign In / Email auth
- Vertical paging quiz feed (TikTok-like)
- Swipe gesture answer (←A, →B, ↑C, ↓D)
- Crowd distribution after answering
- Score & streak tracking

## API

See `qwik-be` for the Spring Boot backend.
