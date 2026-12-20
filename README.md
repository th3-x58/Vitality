# Vitality
Offline-first fitness and weekly exercise tracker for Android. Rule-based workout plans, injury-aware guidance, scheduled set/rest timers.


### Vitality

*Move Better. Live Stronger.*

Vitality is an offline-first personal fitness coaching, exercise guidance, and weekly tracking app designed for Android. Instead of acting as a basic stopwatch, it builds injury-aware weekly workout plans from a local exercise database, guides sets and rest intervals, and tracks daily and weekly progress on-device.

The interface adapts Apple Music's layout grammar—editorial headers, translucent/frosted tab chrome, pill/capsule controls, and crisp card hierarchy—while shifting the color system to warm off-white surfaces, charcoal typography, and maroon/yellow accents so anatomical diagrams stay readable.

#### Core Features

* **Profile & Safety Onboarding:** Collects age, activity level, goals, equipment, and joint/injury limitations to filter movements and flag contraindications without diagnosing injuries.
* **Rule-Based Action Plans:** Generates varied weekly schedules from a bundled JSON exercise library (50+ movements across mobility, strength, balance, cardio, and recovery) with regeneration and manual edits.
* **Guided Execution:** Dedicated exercise views with step-by-step cues, manual rep counters, background-safe countdown and rest timers, pain check-ins, and post-session summaries.
* **Daily & Weekly Tracker:** Switchable daily/weekly views with completion metrics, activity timelines, charts, calendar history, and body-region highlights based strictly on recorded sessions.
* **Nourish Tab (Preview):** Reserved fourth tab staging upcoming Indian nutrition guidance without blocking core workout flows.

#### Stack & Storage

* **App:** Flutter & Dart (mobile-first, responsive)
* **State & Persistence:** Riverpod or Provider with local SQLite or Isar storage, plus JSON/exportable history backups
* **Media & Charts:** Bundled anatomical SVG/raster assets and lightweight local chart components
