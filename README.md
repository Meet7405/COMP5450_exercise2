# Neon Match — Memory Matching Flutter Game

**CS5450 Mobile Programming — Exercise 2**  
Lakehead University | Department of Computer Science  
Instructor: Dr. Sabah Mohammed

---

| Field | Value |
|---|---|
| **Student Name** | Meet Moradiya |
| **Course** | COMP-5450 Mobile Programming |
| **Platform** | Android / iOS (Flutter + Dart) |
| **Min SDK** | API 24 (Android 7.0 Nougat) |
| **Target SDK** | API 36 |
| **Flutter Version** | 3.x (Dart SDK ^3.12.0) |

---

## 1. Project Overview

Neon Match is a fully featured memory matching game built with **Flutter/Dart** for Android and iOS. It belongs to the same genre as the classic *Purble Pairs* tile-matching game — all cards are revealed for a brief memorization window, then turned face-down; the player taps two cards to reveal them, matched pairs stay lit, and mismatched cards flip back after a short delay. The game has been re-imagined with a neon "arcade" aesthetic and an extended scoring and mechanics layer.

**Features implemented:**
- Animated neon menu screen with three game modes (Chill, Blitz, Gauntlet) and a built-in scoring guide
- 3D card flip animation using `AnimationController` + `Matrix4.rotateY`
- **Start-of-round peek**: every card flashes face-up for a mode-dependent window so the player can memorize positions before play begins
- **Combo scoring**: each match scores `base × combo`; consecutive matches with no mismatch grow the multiplier (×2, ×3 …), shown live in the HUD with a pop animation
- **Mismatch penalty**: a wrong pair subtracts points, resets the combo, and (in timed modes) consumes a strike
- **Strikes / lives**: timed modes end the game after a set number of mismatches, shown as hearts in the top bar
- **Countdown vs. count-up timer**: Chill counts up (relaxed), Blitz/Gauntlet count down and end the game at zero
- **Time bonus** added to the final score for fast or time-remaining finishes
- Floating `+points` / `-points` popups on every match attempt
- 24 glowing Material-icon symbols (each with its own neon colour) shuffled with `dart:math Random` on every new game
- Live HUD: numeric score, combo multiplier, timer, and pairs-found counter
- Three grids: 4×4 (Chill, 8 pairs), 5×4 (Blitz, 10 pairs), 6×6 (Gauntlet, 18 pairs)
- Elastic-scale end overlay with a numeric **S / A / B / C rank**, a full score breakdown, and Retry / Menu buttons; distinct **Game Over** state for running out of time or strikes
- Responsive card sizing via `LayoutBuilder` — adapts to any screen size
- "Reset Grid" button reshuffles the board while remaining on the same screen
- Dark radial-gradient background with per-symbol neon glows on borders, icons, and text

---

## 2. Project Structure

```
match_pair_ex2/
├── lib/
│   └── main.dart            # Entire application (1334 lines)
│                            # NeonMatchApp, MenuScreen, GameScreen,
│                            # _MemoryCard, CardModel, DifficultyConfig, Sym
├── android/                 # Android runner (unchanged)
├── ios/                     # iOS runner (unchanged)
├── pubspec.yaml             # Dependencies (flutter SDK only)
├── pubspec.lock
├── analysis_options.yaml
└── test/
    └── widget_test.dart
```

### Key Classes in `main.dart`

| Class / Symbol | Purpose |
|---|---|
| `NeonMatchApp` | `MaterialApp` root; sets dark neon theme and initial route |
| `Neon` | Static neon colour palette (cyan, magenta, lime, amber, violet) |
| `CardModel` | Plain Dart object holding `symbolIndex`, `isFaceUp`, `isMatched`, `id` |
| `Sym` | Immutable pairing of a Material `IconData` with its neon `Color` |
| `kAllSymbols` | 24-symbol pool; shuffled and sliced at game init |
| `DifficultyConfig` | Immutable struct: grid size, peek time, countdown, strikes, base points |
| `kDifficultyMap` | Const map wiring each `Difficulty` to its config |
| `MenuScreen` | Stateful animated mode-selector with pulsing title and scoring guide |
| `GameScreen` | Stateful game: card list, peek/play/win/lose phases, combo + score, timers |
| `GamePhase` | Enum `peeking → playing → won / lost` driving the round lifecycle |
| `_MemoryCard` | `SingleTickerProviderStateMixin` widget; drives 3D Y-axis flip |
| `_ComboBadge` | HUD multiplier with scale-pop animation |
| `_FloatingText` | Animated rising `+/-` score popup |

---

## 3. Configuration and Setup

### Requirements
- Android Studio Hedgehog (2023.1.1) or later **with Flutter plugin installed**
- Flutter SDK 3.x (Dart SDK ^3.12.0) configured in Android Studio
- Android SDK with API 36 platform installed
- JDK 11 or later
- Internet connection for first Gradle sync

### Step 1 — Unzip the Project
Unzip `match_pair_ex2.zip` to a folder of your choice. The project root is the `match_pair_ex2/` folder inside the archive.

### Step 2 — Open in Android Studio
Launch Android Studio and select **File → Open**, then navigate to and select the `match_pair_ex2/` folder. Android Studio will recognise it as a Flutter/Gradle project automatically.

### Step 3 — Flutter Pub Get
Android Studio will prompt you to run `flutter pub get`. Accept the prompt, or open the terminal (**View → Terminal**) and run:

```bash
flutter pub get
```

No additional packages need to be downloaded beyond the Flutter SDK itself.

### Step 4 — Create an Emulator or Connect a Device
Go to **Tools → Device Manager → Create Virtual Device**. Choose *Pixel 6* (or any device supporting API 24+). Select API 36 as the system image and click **Finish**. Alternatively, connect a physical Android device with USB debugging enabled.

### Step 5 — Run the App
Click the green **Run** button in the toolbar, or press **Shift + F10**. Select your emulator or physical device. The app will build, install, and launch automatically.

### Step 6 — Play the Game
1. The app opens on the **Menu Screen**. Tap a mode to start (Chill, Blitz, or Gauntlet).
2. All cards flash face-up — **memorize** them during the peek countdown.
3. Tap any face-down card to flip it; tap a second card to attempt a match.
4. Matching pairs stay lit. Mismatches flip back, cost points, and reset your combo.
5. Chain matches without a mismatch to grow the combo multiplier and score more.
6. Clear every pair to trigger the animated win screen with your score and rank — or run out of time/strikes for **Game Over**.
7. Tap **Retry** to restart the same mode, or **Menu** to return to the mode selector. The **Reset Grid** button reshuffles the board at any time.

---

## 4. Key Dependencies

| Library | Version | Purpose |
|---|---|---|
| `flutter` (SDK) | ^3.x | Core UI framework |
| `dart:math` | built-in | `Random` for shuffle, `min`/`max`, `pi` for flip |
| `dart:async` | built-in | `Timer` for peek, countdown and HUD clock |
| `cupertino_icons` | ^1.0.8 | Icon set |
| `flutter_lints` | ^6.0.0 | Lint rules |

No third-party pub packages are required.

---

## 5. App Screenshots

| Menu Screen | Chill (4×4) |
|:---:|:---:|
| ![Menu](mp_home.png) | ![Chill](mp_chill.png) |

| Blitz (5×4) | Gauntlet (6×6) |
|:---:|:---:|
| ![Blitz](mp_med.png) | ![Gauntlet](mp_hard.png) |

| Win / Score Screen |
|:---:|
| ![Win](mp_score.png) |

---

## 6. Grading Criteria Self-Assessment

| Category | What Was Done | Status | Grade |
|---|---|:---:|:---:|
| Programming (Flutter/Dart) | Pure Flutter/Dart; `StatefulWidget`, `AnimationController`, `TickerProviderStateMixin`, `Timer`, `LayoutBuilder`, `GestureDetector`, enum-driven game phases | Complete | A |
| Functionality (Emulator/Device) | All three modes; peek phase; combo scoring; mismatch penalty + strikes; countdown and count-up timers; card flip animation; win and game-over overlays; retry/menu/reset navigation | Complete | A |
| App Design, Arts, Responsive Design | Neon dark theme with per-symbol glows; animated pulsing title; live combo pop; floating score popups; elastic overlay; responsive grid; tested on physical device | Complete | A |

| Adjustment | Status |
|---|:---:|
| App has minor technical flaws (−3) | None — fully working |
| App does not work or not presented (−15) | Runs on device |
| Failed to turn in resources (−3) | ZIP includes all files |
| Missed deadline (−3/day) | Submitted on time |
| Work only on Chrome/Web (−2) | Native Android/iOS app |
| Work on actual phone device (+2) | Tested on real device |

---

## 7. Technical Notes

**No external packages required.** The entire game uses only Flutter's built-in `dart:math`, `dart:async`, and the `flutter` SDK. Running `flutter pub get` after unzipping is sufficient.

**Round lifecycle.** A `GamePhase` enum drives the game through `peeking → playing → won / lost`. On init, all cards start face-up and the board is locked; a one-second `Timer.periodic` counts down the peek window, then flips every card face-down and starts the main ticker. Win/lose transitions are dispatched outside the ticker's `setState` to avoid nested-`setState` rebuilds.

**Combo scoring.** Each successful match awards `basePointsPerPair × combo`, where `combo` increments on every consecutive match and resets to zero on any mismatch. The best combo reached is tracked and reported on the end screen. A mismatch also applies a flat point penalty (floored at zero) and, in timed modes, consumes a strike.

**Card flip animation.** Each `_MemoryCard` widget owns an `AnimationController` (320 ms, `easeInOut`). The front/back decision is made at `value >= 0.5`, and the Y-rotation angle is computed so the card appears to rotate through the screen plane. `didUpdateWidget` watches for changes to `isFaceUp` or `isMatched` and calls `forward()` or `reverse()` accordingly.

**Game-state locking.** When the second card is tapped, `_locked = true` prevents further taps while the match-check `Future.delayed` is pending, freezing the board briefly after each pair attempt exactly as in classic pair-matching games.

**Timer implementation.** A `dart:async Timer.periodic` fires every second. Chill mode counts elapsed time upward; Blitz and Gauntlet count a fixed budget downward and trigger Game Over at zero. The timer is cancelled on win, loss, and restart.

**Responsive layout.** `LayoutBuilder` inside the grid computes `cardSize = min(availableWidth / cols, availableHeight / rows)` so the board fills the screen correctly on phones ranging from 4-inch to 6.7-inch displays.
