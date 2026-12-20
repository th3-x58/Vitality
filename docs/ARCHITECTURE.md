# Vyayam Architecture Overview

## Layered Structure (`lib/`)

```
lib/
├── main.dart                          # App root, ProviderScope, 4-tab frosted NavigationBar shell
├── core/
│   ├── theme/vitality_theme.dart      # Color tokens (#641E35, #F2C14E, #FAF8F4, #242424) & typography
│   └── widgets/
│       ├── apple_music_components.dart # EditorialHeader, VitalityCard, FrostedSurface, AppleSegmentedPill
│       ├── exercise_illustration.dart  # Bundled SVG renderer + primary/secondary anatomy legend
│       └── anatomical_body_map.dart    # CustomPainter front/back body map for Tracker visualisation
├── models/
│   ├── exercise.dart                  # Exercise schema matching assets/data/exercises.json
│   ├── user_profile.dart              # UserProfile, PhysicalLimitation, IntensityLevel, WeightLogEntry
│   ├── workout_plan.dart              # WeeklyPlan, WorkoutDay, PlannedExercise
│   └── workout_log.dart               # WorkoutSessionLog, ExerciseLogEntry, PainFeedbackLevel
├── services/
│   ├── exercise_repository.dart       # Loads and caches 60 bundled exercises from JSON
│   ├── local_database.dart            # SQLite persistence (profile, plan, sessions, logs, weight, backup)
│   ├── personalisation_engine.dart    # Rule-based programme generator & injury safety filter
│   └── timer_notification_service.dart# MethodChannel bridge to Android notifications
├── state/
│   └── vitality_providers.dart        # Riverpod Notifier & service providers
└── features/
    ├── profile/profile_tab.dart       # Onboarding wizard, profile summary, backup/restore/reset
    ├── action_plan/
    │   ├── action_plan_tab.dart       # Home hero card, 7-day carousel, workout sequence, 60-move library
    │   ├── exercise_detail_sheet.dart # 13-field exercise modal with anatomical diagram
    │   └── workout_player_screen.dart # Live set/rep/timer/rest execution & completion summary
    ├── tracker/tracker_tab.dart       # Daily/Weekly analytics, charts, timeline, body map, calendar
    └── nutrition/nourish_tab.dart     # Nourish Coming Soon screen with Indian meal previews
```

## Persistence & Lifecycle Design

- **Offline SQLite (`sqflite`)**: Stores `user_profile`, `weekly_plan`, `workout_sessions`, `exercise_logs`, `weight_history`, and `active_workout_state` locally in `vitality_fitness.db`.
- **Background-Safe Timers**: Countdown and rest phases store wall-clock `_phaseEndTime` timestamps and implement `WidgetsBindingObserver.didChangeAppLifecycleState` so resuming after screen lock or app minimisation recalculates remaining seconds accurately without drift.
- **Android Notifications**: `MainActivity.kt` exposes a `MethodChannel("com.vitality.app/timer_notifications")` that requests `POST_NOTIFICATIONS` on Android 13+ and fires completion alerts on channel `vitality_workout_timers`.
