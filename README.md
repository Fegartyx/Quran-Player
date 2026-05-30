# Quran Player 🕌

A mobile audio player for the Holy Quran (murottal), built with **Flutter** and
**BLoC**. It lets you browse all 114 surahs, search them, pick a reciter, and
play full-surah recitations with full transport controls — play/pause/resume,
a live progress bar, and seeking via a draggable slider.

> **About the brief.** This project was built against a technical test whose
> wording described a generic *music player* ("search songs by title or
> artist") but specified the **AlQuran.Cloud** API as the data source. Those
> two don't map cleanly: the Quran API serves chapters and recitations, not
> songs. Rather than force awkward "song/artist" labels onto religious content,
> the music-player concepts are mapped to their natural Quranic equivalents:
>
> | Music-player concept | This app |
> |----------------------|----------|
> | Song / track         | **Surah** (chapter) |
> | Artist               | **Reciter** (qari / audio edition) |
> | Search by title      | Search by surah name, meaning, or number |
> | Search by artist     | Filter by reciter |
>
> Every required *capability* (search, play, pause, resume, progress display,
> seeking) is implemented in full.

---

## Features

- **Browse** all 114 surahs with Arabic name, transliteration, meaning, ayah
  count, and revelation type (Meccan/Medinan).
- **Search** instantly (client-side) by name, English meaning, or surah number.
- **Choose a reciter** from the Arabic audio editions exposed by the API.
- **Playback**: play, pause, resume, and a 10-second skip back/forward.
- **Progress display**: current position and total duration, with a live
  progress bar.
- **Seeking**: drag the slider to jump to any point in the recitation.
- **Mini-player** docked on the catalogue screen + a full now-playing screen.
- **Resilient**: typed error handling with a retry flow when the network fails.
- **Custom app icon** (bonus).
- **Tests**: unit, BLoC, and widget tests (bonus).

---

## Architecture

The app follows a layered, **clean-architecture-inspired** structure with a
strict dependency direction: `presentation → data → core`.

```
lib/
├── core/                     # Cross-cutting, framework-agnostic helpers
│   ├── constants/            #   API + CDN endpoints, URL builders
│   ├── theme/                #   Design system (colours, slider theme…)
│   └── utils/                #   Formatters, typed exceptions
│
├── data/                     # Everything I/O
│   ├── models/               #   Surah, Reciter (hand-written JSON parsing)
│   ├── datasources/          #   REST data source + audio-engine wrapper
│   └── repositories/         #   Caching + search; the BLoCs' single entry point
│
└── presentation/             # UI + state
    ├── bloc/
    │   ├── surah/            #   Catalogue: load + search + reciter selection
    │   └── player/           #   Playback lifecycle, position/seek
    ├── pages/                #   CataloguePage, PlayerPage
    └── widgets/              #   SearchField, SurahTile, ProgressBar, MiniPlayer…
```

### Why two BLoCs?

`SurahBloc` owns the **catalogue** (what's available, what's searched, which
reciter is selected). `PlayerBloc` owns **playback** (which surah is loaded,
position, duration, play/pause state). Keeping them separate stops
high-frequency position updates from rebuilding the list, and keeps each BLoC
small and testable.

### Data flow

```
UI event ──▶ Bloc ──▶ Repository ──▶ RemoteDataSource ──▶ AlQuran.Cloud API
   ▲                      │                                      │
   └──── State ◀──────────┴─────────── models ◀─────────── JSON  ┘
```

For audio, the engine's own streams (position/duration/state) are fed **back
into** `PlayerBloc` as internal events, so every state change flows through one
predictable pipeline.

---

## The API

Two hosts are involved — a quirk worth knowing:

1. **REST API** — `https://api.alquran.cloud/v1`
   - `GET /surah` → list of all 114 surahs (metadata).
   - `GET /edition/format/audio` → list of audio editions (reciters).
2. **Media CDN** — `https://cdn.islamic.network/quran`
   Full-surah audio is **not** part of the JSON API (the API works at ayah
   level), so its URLs are constructed directly:
   ```
   https://cdn.islamic.network/quran/audio-surah/{bitrate}/{edition}/{surah}.mp3
   e.g. .../audio-surah/128/ar.alafasy/1.mp3
   ```

Search runs **locally** over the cached 114-surah list — the catalogue is small
and fixed, so a network call per keystroke would only add latency.

---

## State management

**BLoC** (`flutter_bloc` + `equatable`), one of the three options allowed by the
brief. States are immutable `Equatable` value objects; events are sealed class
hierarchies for exhaustive handling.

## Library choices

The brief asks to prioritise your own implementation. Accordingly:

- **JSON parsing** is hand-written (no codegen) so the mapping is explicit.
- **Search, caching, progress math, seek logic** are all implemented directly.
- Two genuinely hard, platform-specific problems are delegated to mature
  libraries: **`http`** (networking) and **`just_audio`** (cross-platform MP3
  streaming/decoding). `just_audio` is hidden behind a custom `AudioHandler`
  interface so the player logic stays testable and swappable.

---

## Getting started

```bash
# 1. Install dependencies
flutter pub get

# 2. (Optional) regenerate the custom launcher icon
flutter pub run flutter_launcher_icons

# 3. Run on a connected device or emulator
flutter run
```

> Audio requires a real device or emulator with network access.

### Running tests

```bash
flutter test
```

Covers:
- `test/unit_test.dart` — formatters, model parsing, URL building.
- `test/bloc_test.dart` — `SurahBloc` (load/search) and `PlayerBloc`
  (load → play, position updates, completion) using a fake audio engine.
- `test/widget_test.dart` — progress bar rendering + seek callback.

---

## Screenshots / recording

> _Add screenshots or a screen recording here after running on a device._

| Catalogue | Now Playing |
|-----------|-------------|
| _(screenshot)_ | _(screenshot)_ |

---

## Known limitations & next steps

- Not every reciter has audio for every surah; an unavailable file surfaces a
  friendly error on the player screen rather than crashing.
- No background-audio service / lock-screen controls yet (would add
  `audio_service`).
- No offline caching of audio; only the metadata lists are cached in memory.
- Playback position isn't persisted across app restarts.

---

## Tech stack

| Concern            | Choice                     |
|--------------------|----------------------------|
| State management   | flutter_bloc + equatable   |
| Networking         | http                       |
| Audio              | just_audio (behind a wrapper) |
| Testing            | flutter_test, bloc_test, mocktail |
| App icon           | flutter_launcher_icons     |
