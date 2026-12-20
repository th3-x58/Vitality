import 'dart:async';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/animated_exercise_demo.dart';
import '../../core/widgets/anatomical_body_map.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../models/workout_log.dart';
import '../../models/workout_plan.dart';
import '../../state/vitality_providers.dart';
import 'exercise_detail_sheet.dart';

enum _PhaseMode { idle, running, paused, rest }

class WorkoutPlayerScreen extends ConsumerStatefulWidget {
  const WorkoutPlayerScreen({
    super.key,
    required this.workoutDay,
    this.initialExerciseIndex = 0,
  });

  final WorkoutDay workoutDay;
  final int initialExerciseIndex;

  @override
  ConsumerState<WorkoutPlayerScreen> createState() =>
      _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends ConsumerState<WorkoutPlayerScreen>
    with WidgetsBindingObserver {
  late int _exerciseIndex;
  int _currentSet = 1;
  int _completedReps = 0;

  _PhaseMode _mode = _PhaseMode.idle;

  // Strictly separated timers so rest intervals NEVER overwrite remaining exercise time.
  int _exerciseRemainingSeconds = 0;
  int _restRemainingSeconds = 0;
  bool _restIsMidSet = false;
  DateTime? _phaseEndTime;
  Timer? _ticker;

  // Top in-app celebration / status banner (no OS notification popup)
  String? _topBannerMessage;
  Timer? _bannerTimer;

  late final String _sessionId;
  late final int _sessionStartMs;
  late DateTime _currentExerciseStartedAt;

  int _totalActiveSeconds = 0;
  int _totalRestSeconds = 0;
  final List<ExerciseLogEntry> _recordedEntries = [];
  bool _showCompletionSummary = false;
  bool _savingSession = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _exerciseIndex = widget.initialExerciseIndex.clamp(
      0,
      widget.workoutDay.exercises.isEmpty
          ? 0
          : widget.workoutDay.exercises.length - 1,
    );
    final now = DateTime.now();
    _sessionId = 'sess_${now.millisecondsSinceEpoch}';
    _sessionStartMs = now.millisecondsSinceEpoch;
    _currentExerciseStartedAt = now;
    _prepareExerciseState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _bannerTimer?.cancel();
    super.dispose();
  }

  /// Keeps exercise and rest countdowns accurate across app minimisation / screen lock.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        (_mode == _PhaseMode.running || _mode == _PhaseMode.rest) &&
        _phaseEndTime != null) {
      final diff = _phaseEndTime!.difference(DateTime.now()).inSeconds;
      if (diff <= 0) {
        _onTimerReachedZero();
      } else {
        setState(() {
          if (_mode == _PhaseMode.rest) {
            _restRemainingSeconds = diff;
          } else {
            _exerciseRemainingSeconds = diff;
          }
        });
      }
    }
  }

  PlannedExercise get _currentPlanned =>
      widget.workoutDay.exercises[_exerciseIndex];

  bool get _isLastExercise =>
      _exerciseIndex >= widget.workoutDay.exercises.length - 1;

  void _showTopBanner(String message) {
    _bannerTimer?.cancel();
    setState(() => _topBannerMessage = message);
    _bannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _topBannerMessage = null);
    });
  }

  void _prepareExerciseState() {
    _ticker?.cancel();
    _currentSet = 1;
    _completedReps = 0;
    _mode = _PhaseMode.idle;
    _phaseEndTime = null;
    _restIsMidSet = false;
    _restRemainingSeconds = 0;
    _currentExerciseStartedAt = DateTime.now();
    _exerciseRemainingSeconds = _currentPlanned.exercise.isTimeBased
        ? _currentPlanned.durationSeconds
        : 0;
  }

  void _startTimerOrSet() {
    if (_mode == _PhaseMode.paused) {
      _resumeTimer();
      return;
    }
    if (_currentPlanned.exercise.isTimeBased) {
      final secs = _exerciseRemainingSeconds > 0
          ? _exerciseRemainingSeconds
          : _currentPlanned.durationSeconds;
      _startExerciseCountdown(secs);
    } else {
      setState(() => _mode = _PhaseMode.running);
    }
  }

  void _startExerciseCountdown(int seconds) {
    _ticker?.cancel();
    _phaseEndTime = DateTime.now().add(Duration(seconds: seconds));
    setState(() {
      _mode = _PhaseMode.running;
      _exerciseRemainingSeconds = seconds;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_phaseEndTime == null) return;
      final left = _phaseEndTime!.difference(DateTime.now()).inSeconds;
      if (left <= 0) {
        _onTimerReachedZero();
      } else if (mounted) {
        setState(() => _exerciseRemainingSeconds = left);
      }
    });
  }

  void _startRestCountdown(int restSeconds, {required bool midSet}) {
    _ticker?.cancel();
    _restIsMidSet = midSet;
    _phaseEndTime = DateTime.now().add(Duration(seconds: restSeconds));
    setState(() {
      _mode = _PhaseMode.rest;
      _restRemainingSeconds = restSeconds;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_phaseEndTime == null) return;
      final left = _phaseEndTime!.difference(DateTime.now()).inSeconds;
      if (left <= 0) {
        _onTimerReachedZero();
      } else if (mounted) {
        setState(() => _restRemainingSeconds = left);
      }
    });
  }

  void _pauseTimer() {
    if (_mode != _PhaseMode.running && _mode != _PhaseMode.rest) return;
    _ticker?.cancel();
    _phaseEndTime = null;
    setState(() => _mode = _PhaseMode.paused);
  }

  void _resumeTimer() {
    if (_mode != _PhaseMode.paused) return;
    if (_currentPlanned.exercise.isTimeBased && _exerciseRemainingSeconds > 0) {
      _startExerciseCountdown(_exerciseRemainingSeconds);
    } else {
      setState(() => _mode = _PhaseMode.running);
    }
  }

  void _startMidSetRest() {
    // Preserve _exerciseRemainingSeconds exactly as-is while running _restRemainingSeconds!
    _ticker?.cancel();
    _phaseEndTime = null;
    _startRestCountdown(_currentPlanned.restSeconds, midSet: true);
  }

  void _resumeFromRest() {
    _ticker?.cancel();
    _phaseEndTime = null;
    final usedRest =
        (_currentPlanned.restSeconds - _restRemainingSeconds).clamp(0, 600);
    _totalRestSeconds += usedRest;

    final strings = ref.read(appStringsProvider);
    final exName = strings.exerciseName(
      _currentPlanned.exercise.id,
      _currentPlanned.exercise.name,
    );
    _showTopBanner(strings.restDoneResume(exName));

    if (_restIsMidSet) {
      // Mid-set rest finished -> resume from exact preserved _exerciseRemainingSeconds!
      _restIsMidSet = false;
      if (_currentPlanned.exercise.isTimeBased &&
          _exerciseRemainingSeconds > 0) {
        _startExerciseCountdown(_exerciseRemainingSeconds);
      } else {
        setState(() => _mode = _PhaseMode.running);
      }
    } else {
      // Between-sets rest finished -> start/ready the next set cleanly
      if (_currentPlanned.exercise.isTimeBased) {
        _startExerciseCountdown(_currentPlanned.durationSeconds);
      } else {
        setState(() => _mode = _PhaseMode.idle);
      }
    }
  }

  Future<void> _onTimerReachedZero() async {
    _ticker?.cancel();
    _phaseEndTime = null;

    if (_mode == _PhaseMode.rest) {
      _restRemainingSeconds = 0;
      _resumeFromRest();
      return;
    }

    // Exercise set timer reached zero -> set complete
    _exerciseRemainingSeconds = 0;
    _totalActiveSeconds += _currentPlanned.durationSeconds;
    await _handleSetCompleted();
  }

  Future<void> _finishRepSet() async {
    if (_mode == _PhaseMode.rest) {
      _resumeFromRest();
      return;
    }
    final targetReps = _currentPlanned.repetitions ?? 10;
    if (_completedReps == 0) {
      _completedReps = targetReps;
    }
    _totalActiveSeconds += (_completedReps * 4).clamp(15, 180);
    await _handleSetCompleted();
  }

  Future<void> _handleSetCompleted() async {
    if (_currentSet < _currentPlanned.sets) {
      setState(() {
        _currentSet++;
        _completedReps = 0;
        if (_currentPlanned.exercise.isTimeBased) {
          _exerciseRemainingSeconds = _currentPlanned.durationSeconds;
        }
      });
      _startRestCountdown(_currentPlanned.restSeconds, midSet: false);
      return;
    }

    // All sets of this exercise completed
    final feedback = await _promptPainFeedback();
    if (!mounted) return;

    final weight = ref.read(vitalityAppProvider).profile?.weightKg ?? 70.0;
    final activeSecs = _currentPlanned.exercise.isTimeBased
        ? _currentPlanned.sets * _currentPlanned.durationSeconds
        : _currentPlanned.sets * ((_currentPlanned.repetitions ?? 10) * 4);
    final estKcal =
        (_currentPlanned.exercise.metValue * 3.5 * weight / 200.0) *
            (activeSecs / 60.0);

    final entry = ExerciseLogEntry(
      sessionId: _sessionId,
      dateIso: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      startedAtEpochMs: _currentExerciseStartedAt.millisecondsSinceEpoch,
      exerciseId: _currentPlanned.exercise.id,
      exerciseName: _currentPlanned.exercise.name,
      category: _currentPlanned.exercise.category,
      illustrationAsset: _currentPlanned.exercise.illustrationAsset,
      status: 'completed',
      setsCompleted: _currentSet,
      repsCompleted: _currentPlanned.exercise.isTimeBased
          ? 0
          : (_currentPlanned.repetitions ?? 10) * _currentSet,
      durationSeconds: activeSecs,
      restSeconds: (_currentPlanned.sets - 1).clamp(0, 10) *
          _currentPlanned.restSeconds,
      bodyRegions: _currentPlanned.exercise.bodyRegions,
      anatomyPrimary: _currentPlanned.exercise.anatomyPrimary,
      anatomySecondary: _currentPlanned.exercise.anatomySecondary,
      benefits: _currentPlanned.exercise.benefits,
      painFeedback: feedback,
      estimatedCalories: estKcal,
    );

    _recordedEntries.removeWhere(
      (e) => e.exerciseId == _currentPlanned.exercise.id,
    );
    _recordedEntries.add(entry);

    if (feedback == PainFeedbackLevel.moderate ||
        feedback == PainFeedbackLevel.severe) {
      await _showPainSafetyAlert(feedback);
    }

    if (!mounted) return;
    final strings = ref.read(appStringsProvider);
    final exName = strings.exerciseName(
      _currentPlanned.exercise.id,
      _currentPlanned.exercise.name,
    );
    _showTopBanner(strings.hurrayDone(exName));

    if (!_isLastExercise) {
      setState(() {
        _exerciseIndex++;
        _prepareExerciseState();
      });
    } else {
      await _finishWorkout();
    }
  }

  Future<void> _skipCurrentExercise() async {
    _ticker?.cancel();
    _phaseEndTime = null;
    final entry = ExerciseLogEntry(
      sessionId: _sessionId,
      dateIso: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      startedAtEpochMs: _currentExerciseStartedAt.millisecondsSinceEpoch,
      exerciseId: _currentPlanned.exercise.id,
      exerciseName: _currentPlanned.exercise.name,
      category: _currentPlanned.exercise.category,
      illustrationAsset: _currentPlanned.exercise.illustrationAsset,
      status: 'skipped',
      setsCompleted: 0,
      repsCompleted: 0,
      durationSeconds: 0,
      restSeconds: 0,
      bodyRegions: _currentPlanned.exercise.bodyRegions,
      anatomyPrimary: _currentPlanned.exercise.anatomyPrimary,
      anatomySecondary: _currentPlanned.exercise.anatomySecondary,
      benefits: _currentPlanned.exercise.benefits,
      painFeedback: PainFeedbackLevel.none,
      estimatedCalories: 0,
    );
    _recordedEntries.removeWhere(
      (e) => e.exerciseId == _currentPlanned.exercise.id,
    );
    _recordedEntries.add(entry);

    if (!_isLastExercise) {
      setState(() {
        _exerciseIndex++;
        _prepareExerciseState();
      });
    } else {
      await _finishWorkout();
    }
  }

  void _goPreviousExercise() {
    if (_exerciseIndex <= 0) return;
    setState(() {
      _exerciseIndex--;
      _prepareExerciseState();
    });
  }

  Future<void> _finishWorkout() async {
    _ticker?.cancel();
    _phaseEndTime = null;
    if (_savingSession || _showCompletionSummary) return;

    // If on the last exercise and it wasn't recorded yet, record it as completed if user clicks Finish
    final currentRecorded = _recordedEntries.any(
      (e) => e.exerciseId == _currentPlanned.exercise.id,
    );
    if (!currentRecorded && _isLastExercise) {
      final weight = ref.read(vitalityAppProvider).profile?.weightKg ?? 70.0;
      final activeSecs = _currentPlanned.exercise.isTimeBased
          ? _currentPlanned.sets * _currentPlanned.durationSeconds
          : _currentPlanned.sets * ((_currentPlanned.repetitions ?? 10) * 4);
      final estKcal =
          (_currentPlanned.exercise.metValue * 3.5 * weight / 200.0) *
              (activeSecs / 60.0);
      _recordedEntries.add(
        ExerciseLogEntry(
          sessionId: _sessionId,
          dateIso: DateFormat('yyyy-MM-dd').format(DateTime.now()),
          startedAtEpochMs: _currentExerciseStartedAt.millisecondsSinceEpoch,
          exerciseId: _currentPlanned.exercise.id,
          exerciseName: _currentPlanned.exercise.name,
          category: _currentPlanned.exercise.category,
          illustrationAsset: _currentPlanned.exercise.illustrationAsset,
          status: 'completed',
          setsCompleted: _currentSet,
          repsCompleted: _currentPlanned.exercise.isTimeBased
              ? 0
              : (_currentPlanned.repetitions ?? 10) * _currentSet,
          durationSeconds: activeSecs,
          restSeconds: (_currentPlanned.sets - 1).clamp(0, 10) *
              _currentPlanned.restSeconds,
          bodyRegions: _currentPlanned.exercise.bodyRegions,
          anatomyPrimary: _currentPlanned.exercise.anatomyPrimary,
          anatomySecondary: _currentPlanned.exercise.anatomySecondary,
          benefits: _currentPlanned.exercise.benefits,
          painFeedback: PainFeedbackLevel.none,
          estimatedCalories: estKcal,
        ),
      );
    }

    setState(() => _savingSession = true);
    final completedEntries =
        _recordedEntries.where((e) => e.isCompleted).toList();
    final skippedEntries =
        _recordedEntries.where((e) => !e.isCompleted).toList();
    final plannedCount = widget.workoutDay.exercises.length;
    final pct = plannedCount == 0
        ? 0.0
        : (completedEntries.length / plannedCount) * 100.0;
    final totalActive = completedEntries.fold<int>(
      0,
      (sum, e) => sum + e.durationSeconds,
    );
    final totalRest = completedEntries.fold<int>(
      0,
      (sum, e) => sum + e.restSeconds,
    );
    final totalKcal = completedEntries.fold<double>(
      0,
      (sum, e) => sum + e.estimatedCalories,
    );

    final session = WorkoutSessionLog(
      sessionId: _sessionId,
      dateIso: DateFormat('yyyy-MM-dd').format(DateTime.now()),
      dayIndex: widget.workoutDay.dayIndex,
      workoutTitle: widget.workoutDay.title,
      startedAtEpochMs: _sessionStartMs,
      completedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      totalActiveSeconds: totalActive > 0 ? totalActive : _totalActiveSeconds,
      totalRestSeconds: totalRest > 0 ? totalRest : _totalRestSeconds,
      plannedExerciseCount: plannedCount,
      completedExerciseCount: completedEntries.length,
      skippedExerciseCount: skippedEntries.length,
      completionPercentage: pct,
      estimatedCalories: totalKcal,
    );

    if (_recordedEntries.isNotEmpty) {
      await ref.read(vitalityAppProvider.notifier).recordCompletedSession(
            session: session,
            entries: _recordedEntries,
          );
    }

    if (mounted) {
      setState(() {
        _savingSession = false;
        _showCompletionSummary = true;
      });
    }
  }

  Future<PainFeedbackLevel> _promptPainFeedback() async {
    final chosen = await showDialog<PainFeedbackLevel>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('How did that feel?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Comfort check for ${_currentPlanned.exercise.name}:',
            ),
            const SizedBox(height: 12),
            for (final level in PainFeedbackLevel.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, level),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      foregroundColor: level == PainFeedbackLevel.severe
                          ? VitalityColors.danger
                          : VitalityColors.textPrimary,
                    ),
                    child: Text(level.label),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    return chosen ?? PainFeedbackLevel.none;
  }

  Future<void> _showPainSafetyAlert(PainFeedbackLevel level) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gentle Safety Reminder'),
        content: Text(
          'You noted ${level.label.toLowerCase()} during ${_currentPlanned.exercise.name}. '
          'Please stop this movement if discomfort persists and avoid forcing painful ranges.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Understood'),
          ),
        ],
      ),
    );
  }

  String _formatClock(int seconds) {
    final clamped = seconds.clamp(0, 36000);
    final m = (clamped ~/ 60).toString().padLeft(2, '0');
    final s = (clamped % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final strings = ref.watch(appStringsProvider);

    if (_showCompletionSummary) {
      return _CompletionSummaryScaffold(
        workoutDay: widget.workoutDay,
        recordedEntries: _recordedEntries,
        strings: strings,
        onDone: () => Navigator.pop(context),
      );
    }

    final planned = _currentPlanned;
    final ex = planned.exercise;
    final loc = ex.localized(lang.code);
    final exTitle = loc.name;
    final totalEx = widget.workoutDay.exercises.length;
    final overallProgress = (_exerciseIndex + 1) / totalEx;

    return Scaffold(
      backgroundColor: VitalityColors.background,
      appBar: AppBar(
        title: Text(
          '${_exerciseIndex + 1} / $totalEx · ${widget.workoutDay.dayName}',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      // Wide bottom Finish bar appears ONLY on the last scheduled exercise
      bottomNavigationBar: _isLastExercise
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: const BoxDecoration(
                  color: VitalityColors.surface,
                  border: Border(
                    top: BorderSide(color: VitalityColors.border),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _finishWorkout,
                    style: FilledButton.styleFrom(
                      backgroundColor: VitalityColors.primary,
                      foregroundColor: VitalityColors.textPrimary,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(strings.tr('finish_workout')),
                  ),
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              key: const Key('player_list'),
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: overallProgress,
                    minHeight: 6,
                    backgroundColor: VitalityColors.secondary,
                    color: VitalityColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 14),
                // Live animated movement demonstration (tap to enlarge full details)
                Center(
                  child: GestureDetector(
                    onTap: () => showExerciseDetailSheet(
                      context,
                      exercise: ex,
                      planned: planned,
                      language: lang,
                    ),
                    child: AnimatedExerciseDemo(
                      exerciseId: ex.id,
                      pose: ex.pose,
                      anatomyPrimary: ex.anatomyPrimary,
                      anatomySecondary: ex.anatomySecondary,
                      size: 184,
                      isPlaying: _mode != _PhaseMode.rest &&
                          _mode != _PhaseMode.paused,
                      language: lang,
                      showLegend: true,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  exTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  loc.primaryMuscles.join(', '),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: VitalityColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 14),
                // Separated Exercise & Rest Timer Card
                VitalityCard(
                  color: _mode == _PhaseMode.rest
                      ? VitalityColors.secondarySoft
                      : VitalityColors.surface,
                  borderColor: _mode == _PhaseMode.rest
                      ? VitalityColors.primary
                      : VitalityColors.border,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          VitalityBadge(
                            label: _mode == _PhaseMode.rest
                                ? 'REST INTERVAL'
                                : 'SET $_currentSet OF ${planned.sets}',
                            backgroundColor: _mode == _PhaseMode.rest
                                ? VitalityColors.accentSoft
                                : VitalityColors.secondary,
                          ),
                          Text(
                            'Rest: ${planned.restSeconds}s',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: VitalityColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_mode == _PhaseMode.rest) ...[
                        Text(
                          _formatClock(_restRemainingSeconds),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                            color: VitalityColors.primaryDark,
                          ),
                        ),
                        if (_restIsMidSet &&
                            ex.isTimeBased &&
                            _exerciseRemainingSeconds > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: VitalityBadge(
                              label:
                                  '${strings.tr('paused_at')} ${_formatClock(_exerciseRemainingSeconds)}',
                              backgroundColor: VitalityColors.surface,
                            ),
                          ),
                      ] else if (ex.isTimeBased) ...[
                        Text(
                          _formatClock(_exerciseRemainingSeconds),
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                            color: VitalityColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Target: ${_formatClock(planned.durationSeconds)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ] else ...[
                        Text(
                          '$_completedReps / ${planned.repetitions ?? 10} reps',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            color: VitalityColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton.filledTonal(
                              onPressed: _completedReps > 0
                                  ? () => setState(() => _completedReps--)
                                  : null,
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            const SizedBox(width: 14),
                            FilledButton(
                              onPressed: () =>
                                  setState(() => _completedReps++),
                              style: FilledButton.styleFrom(
                                backgroundColor: VitalityColors.secondary,
                                foregroundColor: VitalityColors.textPrimary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                              ),
                              child: const Text('+1 REP'),
                            ),
                            const SizedBox(width: 14),
                            TextButton(
                              onPressed: () => setState(
                                () => _completedReps = planned.repetitions ?? 10,
                              ),
                              child: const Text('All'),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          if (_mode == _PhaseMode.idle)
                            AppleMusicActionButton(
                              label: strings.tr('start'),
                              icon: Icons.play_arrow_rounded,
                              onPressed: _startTimerOrSet,
                            ),
                          if (_mode == _PhaseMode.running)
                            AppleMusicActionButton(
                              label: strings.tr('pause'),
                              icon: Icons.pause_rounded,
                              isPrimary: false,
                              onPressed: _pauseTimer,
                            ),
                          if (_mode == _PhaseMode.paused)
                            AppleMusicActionButton(
                              label: strings.tr('resume'),
                              icon: Icons.play_arrow_rounded,
                              onPressed: _resumeTimer,
                            ),
                          if (_mode == _PhaseMode.rest)
                            AppleMusicActionButton(
                              label: strings.tr('next_set'),
                              icon: Icons.play_arrow_rounded,
                              onPressed: _resumeFromRest,
                            ),
                          if (!ex.isTimeBased && _mode != _PhaseMode.rest)
                            AppleMusicActionButton(
                              label: strings.tr('finish_set'),
                              icon: Icons.check_rounded,
                              onPressed: _finishRepSet,
                            ),
                          if (_mode != _PhaseMode.rest)
                            AppleMusicActionButton(
                              label: strings.tr('rest'),
                              icon: Icons.hourglass_bottom_rounded,
                              isPrimary: false,
                              isCompact: true,
                              onPressed: _startMidSetRest,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Clean Previous / Skip navigation (no accidental Finish here!)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            _exerciseIndex > 0 ? _goPreviousExercise : null,
                        icon: const Icon(Icons.chevron_left_rounded, size: 20),
                        label: Text(strings.tr('previous')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _skipCurrentExercise,
                        icon: const Icon(Icons.skip_next_rounded, size: 20),
                        label: Text(strings.tr('skip')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                VitalityCard(
                  onTap: () => showExerciseDetailSheet(
                    context,
                    exercise: ex,
                    planned: planned,
                    language: lang,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.tr('form_cues_tap'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: VitalityColors.primaryDark,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (var i = 0; i < loc.executionInstructions.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${i + 1}. ${loc.executionInstructions[i]}',
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            // In-app top tab notification banner
            Positioned(
              top: 8,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: _topBannerMessage == null,
                child: AnimatedSlide(
                  offset: _topBannerMessage == null
                      ? const Offset(0, -1.5)
                      : Offset.zero,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _topBannerMessage == null ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 220),
                    child: Material(
                      color: VitalityColors.primaryDark,
                      borderRadius: BorderRadius.circular(24),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.celebration_rounded,
                              color: VitalityColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _topBannerMessage ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionSummaryScaffold extends StatelessWidget {
  const _CompletionSummaryScaffold({
    required this.workoutDay,
    required this.recordedEntries,
    required this.strings,
    required this.onDone,
  });

  final WorkoutDay workoutDay;
  final List<ExerciseLogEntry> recordedEntries;
  final AppStrings strings;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final completed = recordedEntries.where((e) => e.isCompleted).toList();
    final skipped = recordedEntries.where((e) => !e.isCompleted).toList();
    final plannedCount = workoutDay.exercises.length;
    final pct = plannedCount == 0
        ? 0
        : ((completed.length / plannedCount) * 100).round();
    final totalActiveSecs =
        completed.fold<int>(0, (s, e) => s + e.durationSeconds);
    final totalRestSecs =
        completed.fold<int>(0, (s, e) => s + e.restSeconds);
    final totalSets = completed.fold<int>(0, (s, e) => s + e.setsCompleted);
    final totalReps = completed.fold<int>(0, (s, e) => s + e.repsCompleted);

    final primaryZones = <String>{};
    final secondaryZones = <String>{};
    final benefits = <String>{};

    for (final e in completed) {
      primaryZones.addAll(e.anatomyPrimary);
      secondaryZones.addAll(e.anatomySecondary);
      if (e.benefits.isNotEmpty) benefits.add(e.benefits.first);
    }

    return Scaffold(
      backgroundColor: VitalityColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 10),
            VitalityCard(
              color: VitalityColors.secondary,
              borderColor: VitalityColors.primary,
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VitalityBadge(
                          label: strings.tr('session_recorded'),
                          backgroundColor: VitalityColors.surface,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          strings.tr('steady_work'),
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${completed.length} / $plannedCount exercises ($pct%)',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GentleProgressRing(
                    progress: pct / 100.0,
                    centerText: '$pct%',
                    size: 74,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            VitalityCard(
              child: Wrap(
                spacing: 16,
                runSpacing: 14,
                children: [
                  _StatPair(
                    label: 'Duration',
                    value: '${(totalActiveSecs / 60).ceil()} min',
                  ),
                  _StatPair(
                    label: 'Sets & Reps',
                    value: '$totalSets sets · $totalReps reps',
                  ),
                  _StatPair(
                    label: 'Rest',
                    value: '${(totalRestSecs / 60).round()} min',
                  ),
                  _StatPair(
                    label: 'Skipped',
                    value: '${skipped.length}',
                  ),
                ],
              ),
            ),
            if (completed.isNotEmpty) ...[
              const SizedBox(height: 16),
              VitalityCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Body Regions Trained',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    AnatomicalBodyMap(
                      primaryZones: primaryZones,
                      secondaryZones: secondaryZones,
                      height: 205,
                    ),
                    if (benefits.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      for (final b in benefits.take(4))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('• $b'),
                        ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            AppleMusicActionButton(
              label: strings.tr('done_back_plan'),
              icon: Icons.check_circle_outline_rounded,
              onPressed: onDone,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPair extends StatelessWidget {
  const _StatPair({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: VitalityColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: VitalityColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
