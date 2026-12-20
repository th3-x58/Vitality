import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../models/user_profile.dart';
import '../../state/vitality_providers.dart';

class ProfileTab extends ConsumerStatefulWidget {
  const ProfileTab({super.key});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  bool _isEditing = false;

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(vitalityAppProvider);
    final profile = appState.profile;

    if (appState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (profile == null || !profile.onboardingCompleted || _isEditing) {
      return _ProfileOnboardingForm(
        initialProfile: profile,
        isEditingExisting: profile != null && profile.onboardingCompleted,
        onCancelEdit: () => setState(() => _isEditing = false),
        onSaved: (updated) async {
          final messenger = ScaffoldMessenger.of(context);
          await ref
              .read(vitalityAppProvider.notifier)
              .saveProfileAndGeneratePlan(updated);
          if (mounted) {
            setState(() => _isEditing = false);
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Personalised weekly Action Plan generated.'),
                backgroundColor: VitalityColors.primary,
              ),
            );
          }
        },
      );
    }

    return _ProfileSummaryView(
      profile: profile,
      flaggedExercises: appState.weeklyPlan?.flaggedExerciseNames ?? const [],
      safetyBanner: appState.weeklyPlan?.safetyBanner,
      onEditPressed: () => setState(() => _isEditing = true),
    );
  }
}

class _ProfileSummaryView extends ConsumerWidget {
  const _ProfileSummaryView({
    required this.profile,
    required this.flaggedExercises,
    required this.safetyBanner,
    required this.onEditPressed,
  });

  final UserProfile profile;
  final List<String> flaggedExercises;
  final String? safetyBanner;
  final VoidCallback onEditPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final lang = ref.watch(languageProvider);
    final displayName =
        profile.name.trim().isEmpty ? 'Your Fitness Profile' : profile.name.trim();
    final bmi = profile.bmi;

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        EditorialHeader(
          eyebrow: strings.tr('tab_profile'),
          title: displayName,
          subtitle: 'Vyayam · ${strings.tr('tagline')}',
          trailing: CircleAvatar(
            radius: 24,
            backgroundColor: VitalityColors.primary,
            child: Text(
              displayName.characters.first.toUpperCase(),
              style: const TextStyle(
                color: VitalityColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: AppleMusicActionButton(
                  label: strings.tr('edit_profile'),
                  icon: Icons.tune_rounded,
                  onPressed: onEditPressed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppleMusicActionButton(
                  label: strings.tr('regenerate_plan'),
                  icon: Icons.refresh_rounded,
                  isPrimary: false,
                  onPressed: () async {
                    await ref
                        .read(vitalityAppProvider.notifier)
                        .regeneratePlanOnly();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Weekly Action Plan refreshed.'),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        SectionHeading(title: strings.tr('language')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppLanguage.values.map((l) {
                return ChoiceChip(
                  label: Text('${l.nativeName} (${l.shortLabel})'),
                  selected: lang == l,
                  onSelected: (_) =>
                      ref.read(languageProvider.notifier).setLanguage(l),
                );
              }).toList(),
            ),
          ),
        ),
        const SectionHeading(title: 'Body & Activity Snapshot'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _MetricChip(label: 'Age', value: '${profile.age} yrs'),
                    _MetricChip(label: 'Gender', value: profile.gender),
                    _MetricChip(
                      label: 'Height',
                      value: '${profile.heightCm.toStringAsFixed(0)} cm',
                    ),
                    _MetricChip(
                      label: 'Weight',
                      value: '${profile.weightKg.toStringAsFixed(1)} kg',
                    ),
                    _MetricChip(
                      label: 'Activity',
                      value: profile.activityLevel.label,
                    ),
                    _MetricChip(
                      label: 'Intensity',
                      value: profile.intensity.title,
                    ),
                  ],
                ),
                if (bmi != null) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: VitalityColors.secondarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'BMI ${bmi.toStringAsFixed(1)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: VitalityColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${profile.bmiReferenceLabel}. Provided as general information only, not a complete assessment of health.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Safety & Physical Limitations'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            color: profile.hasAnyLimitation
                ? VitalityColors.warningSoft
                : VitalityColors.surface,
            borderColor: profile.hasAnyLimitation
                ? const Color(0xFFE9C48B)
                : VitalityColors.border,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!profile.hasAnyLimitation)
                  const Text(
                    'No joint stiffness or physical limitations recorded. Remember to stop any exercise immediately if sharp pain occurs.',
                  )
                else ...[
                  for (final lim in profile.limitations) ...[
                    Row(
                      children: [
                        const Icon(
                          Icons.health_and_safety_rounded,
                          size: 18,
                          color: VitalityColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${lim.region} · ${lim.issueType} (${lim.duration})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    if (lim.notes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 26, top: 2),
                        child: Text(lim.notes),
                      ),
                    const SizedBox(height: 8),
                  ],
                  if (flaggedExercises.isNotEmpty) ...[
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      'Automatically excluded exercises: ${flaggedExercises.join(', ')}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: VitalityColors.primary,
                      ),
                    ),
                  ],
                ],
                if (safetyBanner != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    safetyBanner!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: VitalityColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                if (profile.professionalClearanceNotes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Approved guidance notes: ${profile.professionalClearanceNotes}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Goals & Schedule'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${profile.daysPerWeek} days/week · ${profile.preferredDurationMinutes} min · ${profile.preferredLocation}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: VitalityColors.primary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: profile.fitnessGoals
                      .map(
                        (g) => VitalityBadge(
                          label: g.split('(').first.trim(),
                          backgroundColor: VitalityColors.primaryTint,
                          textColor: VitalityColors.primary,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Available equipment & activities: ${profile.availableEquipment.join(', ')}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Data & Local Backup'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.monitor_weight_outlined,
                    color: VitalityColors.primary,
                  ),
                  title: const Text('Log Body Weight'),
                  subtitle: Text(
                    'Current: ${profile.weightKg.toStringAsFixed(1)} kg',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showWeightDialog(context, ref, profile.weightKg),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.ios_share_rounded,
                    color: VitalityColors.primary,
                  ),
                  title: const Text('Export Workout History & Backup'),
                  subtitle: const Text('Share or save local JSON backup'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final jsonStr = await ref
                        .read(vitalityAppProvider.notifier)
                        .exportBackupJson();
                    await Clipboard.setData(ClipboardData(text: jsonStr));
                    await ref.read(timerNotificationProvider).shareText(
                          text: jsonStr,
                          subject: 'Vyayam Fitness Backup',
                        );
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Backup exported and copied to clipboard.',
                        ),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restore_rounded,
                    color: VitalityColors.primary,
                  ),
                  title: const Text('Restore From Backup JSON'),
                  subtitle: const Text('Paste previously exported backup data'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showRestoreDialog(context, ref),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: VitalityColors.danger,
                  ),
                  title: const Text(
                    'Reset Workout History',
                    style: TextStyle(color: VitalityColors.danger),
                  ),
                  subtitle: const Text('Clears logged sessions and analytics'),
                  onTap: () => _confirmResetHistory(context, ref),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showWeightDialog(
    BuildContext context,
    WidgetRef ref,
    double currentKg,
  ) async {
    final ctrl = TextEditingController(text: currentKg.toStringAsFixed(1));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Body Weight'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            suffixText: 'kg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final parsed = double.tryParse(ctrl.text.trim());
              if (parsed != null && parsed >= 25 && parsed <= 300) {
                await ref
                    .read(vitalityAppProvider.notifier)
                    .logWeightEntry(parsed);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRestoreDialog(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Backup'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste exported Vyayam backup JSON here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              try {
                await ref
                    .read(vitalityAppProvider.notifier)
                    .restoreBackupJson(ctrl.text.trim());
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Backup restored locally.')),
                  );
                }
              } catch (_) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid backup JSON.')),
                  );
                }
              }
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmResetHistory(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Workout History?'),
        content: const Text(
          'This removes all completed workout logs and daily/weekly analytics. Your profile and weekly plan will remain intact.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: VitalityColors.danger,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(vitalityAppProvider.notifier).resetAllTrackingHistory();
    }
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: VitalityColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: VitalityColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: VitalityColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOnboardingForm extends StatefulWidget {
  const _ProfileOnboardingForm({
    required this.initialProfile,
    required this.isEditingExisting,
    required this.onCancelEdit,
    required this.onSaved,
  });

  final UserProfile? initialProfile;
  final bool isEditingExisting;
  final VoidCallback onCancelEdit;
  final Future<void> Function(UserProfile profile) onSaved;

  @override
  State<_ProfileOnboardingForm> createState() => _ProfileOnboardingFormState();
}

class _ProfileOnboardingFormState extends State<_ProfileOnboardingForm> {
  int _step = 0;
  bool _saving = false;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _avoidCtrl;
  late final TextEditingController _clearanceCtrl;

  String _gender = 'Male';
  ActivityLevel _activity = ActivityLevel.lightlyActive;
  String _experience = 'Some experience';
  final Map<String, PhysicalLimitation> _limitations = {};
  final Set<String> _goals = {
    'Strength and muscle preservation',
    'Core strength and stability',
    'Joint mobility',
  };
  IntensityLevel _intensity = IntensityLevel.moderate;
  int _daysPerWeek = 5;
  int _durationMinutes = 45;
  String _location = 'Home';
  final Set<String> _equipment = {
    'Bodyweight only',
    'Walking',
    'Sturdy chair',
    'Exercise mat',
  };

  @override
  void initState() {
    super.initState();
    final p = widget.initialProfile;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _ageCtrl = TextEditingController(text: (p?.age ?? 35).toString());
    _heightCtrl =
        TextEditingController(text: (p?.heightCm ?? 170).toStringAsFixed(0));
    _weightCtrl =
        TextEditingController(text: (p?.weightKg ?? 72).toStringAsFixed(1));
    _avoidCtrl = TextEditingController(text: p?.avoidExercisesText ?? '');
    _clearanceCtrl =
        TextEditingController(text: p?.professionalClearanceNotes ?? '');

    if (p != null) {
      _gender = p.gender;
      _activity = p.activityLevel;
      _experience = p.previousExperience;
      for (final l in p.limitations) {
        _limitations[l.region] = l;
      }
      _goals
        ..clear()
        ..addAll(p.fitnessGoals);
      _intensity = p.intensity;
      _daysPerWeek = p.daysPerWeek;
      _durationMinutes = p.preferredDurationMinutes;
      _location = p.preferredLocation;
      _equipment
        ..clear()
        ..addAll(p.availableEquipment);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _avoidCtrl.dispose();
    _clearanceCtrl.dispose();
    super.dispose();
  }

  double? get _liveBmi {
    final h = double.tryParse(_heightCtrl.text.trim()) ?? 0;
    final w = double.tryParse(_weightCtrl.text.trim()) ?? 0;
    if (h <= 0 || w <= 0) return null;
    final hm = h / 100.0;
    return w / (hm * hm);
  }

  Future<void> _submit() async {
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 35;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? 170;
    final weight = double.tryParse(_weightCtrl.text.trim()) ?? 70;
    if (age < 13 || age > 105) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid age (13–105).')),
      );
      setState(() => _step = 0);
      return;
    }
    if (_goals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one fitness goal.')),
      );
      setState(() => _step = 2);
      return;
    }

    setState(() => _saving = true);
    final profile = UserProfile(
      name: _nameCtrl.text.trim(),
      age: age,
      gender: _gender,
      heightCm: height.clamp(100, 240),
      weightKg: weight.clamp(25, 280),
      activityLevel: _activity,
      limitations: _limitations.values.toList(),
      previousExperience: _experience,
      avoidExercisesText: _avoidCtrl.text.trim(),
      professionalClearanceNotes: _clearanceCtrl.text.trim(),
      fitnessGoals: _goals.toList(),
      intensity: _intensity,
      daysPerWeek: _daysPerWeek,
      preferredDurationMinutes: _durationMinutes,
      preferredLocation: _location,
      availableEquipment:
          _equipment.isEmpty ? const ['Bodyweight only'] : _equipment.toList(),
      onboardingCompleted: true,
    );
    await widget.onSaved(profile);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    const stepLabels = [
      'Profile',
      'Condition',
      'Objectives',
      'Intensity & Plan',
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        EditorialHeader(
          eyebrow: widget.isEditingExisting
              ? 'Update Profile'
              : 'Welcome to Vyayam',
          title: widget.isEditingExisting
              ? 'Refine Your Plan'
              : 'Move Better.\nLive Stronger.',
          subtitle:
              'Step ${_step + 1} of 4 · Personalised exercise programming, offline-first.',
          trailing: widget.isEditingExisting
              ? TextButton(
                  onPressed: widget.onCancelEdit,
                  child: const Text('Cancel'),
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(stepLabels.length, (i) {
                final active = i == _step;
                final done = i < _step;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${i + 1}. ${stepLabels[i]}'),
                    selected: active,
                    avatar: done
                        ? const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: VitalityColors.success,
                          )
                        : null,
                    onSelected: (_) => setState(() => _step = i),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: switch (_step) {
            0 => _buildPersonalInfoStep(),
            1 => _buildPhysicalConditionStep(),
            2 => _buildGoalsStep(),
            _ => _buildIntensityScheduleStep(),
          },
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              if (_step > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _step--),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: _step < 3
                    ? FilledButton.icon(
                        onPressed: () => setState(() => _step++),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Continue'),
                      )
                    : FilledButton.icon(
                        onPressed: _saving ? null : _submit,
                        icon: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.auto_awesome_rounded),
                        label: const Text('GENERATE MY ACTION PLAN'),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoStep() {
    final bmi = _liveBmi;
    return VitalityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Personal Information',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Name (optional)',
              hintText: 'e.g. zyx',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age (years)'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: const ['Male', 'Female', 'Non-binary', 'Prefer not to say']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v ?? _gender),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Height (cm)',
                    suffixText: 'cm',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _weightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Weight (kg)',
                    suffixText: 'kg',
                  ),
                ),
              ),
            ],
          ),
          if (bmi != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: VitalityColors.secondarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(
                    'BMI: ${bmi.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: VitalityColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'General information only—not a complete assessment of health.',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Current Activity Level',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final level in ActivityLevel.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SelectableTile(
                title: level.label,
                subtitle: level.description,
                selected: _activity == level,
                onTap: () => setState(() => _activity = level),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPhysicalConditionStep() {
    return VitalityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Physical Condition & Joint Safety',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Select any body regions with injuries, stiffness, discomfort, or mobility restrictions. Vyayam uses this to avoid unsuitable exercises—it never diagnoses injuries.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: UserProfile.allBodyRegions.map((region) {
              final selected = _limitations.containsKey(region);
              return FilterChip(
                label: Text(region),
                selected: selected,
                onSelected: (on) {
                  setState(() {
                    if (on) {
                      _limitations[region] = PhysicalLimitation(
                        region: region,
                        issueType: 'Joint stiffness',
                        duration: '1–6 months',
                      );
                    } else {
                      _limitations.remove(region);
                    }
                  });
                },
              );
            }).toList(),
          ),
          if (_limitations.isNotEmpty) ...[
            const SizedBox(height: 16),
            for (final region in _limitations.keys.toList())
              _LimitationDetailEditor(
                limitation: _limitations[region]!,
                onChanged: (updated) {
                  setState(() => _limitations[region] = updated);
                },
              ),
          ],
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _experience,
            decoration: const InputDecoration(
              labelText: 'Previous exercise experience',
            ),
            items: const [
              'New to structured exercise',
              'Some experience',
              'Consistent past training',
              'Returning after a break',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _experience = v ?? _experience),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _avoidCtrl,
            decoration: const InputDecoration(
              labelText: 'Exercises you cannot comfortably perform (optional)',
              hintText: 'e.g. Overhead press, deep squats',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _clearanceCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Professionally approved restrictions (optional)',
              hintText: 'e.g. Physiotherapist advised avoiding loaded overhead lifts',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsStep() {
    return VitalityCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What would you like to improve?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            'Select one or more objectives to shape your weekly balance.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          for (final goal in UserProfile.allFitnessGoals)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SelectableTile(
                title: goal,
                selected: _goals.contains(goal),
                multiSelect: true,
                onTap: () {
                  setState(() {
                    if (_goals.contains(goal)) {
                      _goals.remove(goal);
                    } else {
                      _goals.add(goal);
                    }
                  });
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIntensityScheduleStep() {
    return Column(
      children: [
        VitalityCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How challenging should your exercise programme be?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Choose based on your current movement capacity—not age alone.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              for (final level in IntensityLevel.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _SelectableTile(
                    title: level.title,
                    subtitle: level.description,
                    selected: _intensity == level,
                    onTap: () => setState(() => _intensity = level),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        VitalityCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exercise Schedule & Equipment',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              Text(
                'Days per week: $_daysPerWeek days',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _daysPerWeek.toDouble(),
                min: 1,
                max: 7,
                divisions: 6,
                label: '$_daysPerWeek days',
                activeColor: VitalityColors.primary,
                onChanged: (v) => setState(() => _daysPerWeek = v.round()),
              ),
              const SizedBox(height: 8),
              Text(
                'Preferred duration',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [20, 30, 45, 60, 75].map((mins) {
                  return ChoiceChip(
                    label: Text('$mins min'),
                    selected: _durationMinutes == mins,
                    onSelected: (_) => setState(() => _durationMinutes = mins),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Preferred exercise location',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Home', 'Gym', 'Outdoors'].map((loc) {
                  return ChoiceChip(
                    label: Text(loc),
                    selected: _location == loc,
                    onSelected: (_) => setState(() => _location = loc),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Available equipment & preferred activities',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: UserProfile.allEquipmentOptions.map((eq) {
                  return FilterChip(
                    label: Text(eq),
                    selected: _equipment.contains(eq),
                    onSelected: (on) {
                      setState(() {
                        if (on) {
                          _equipment.add(eq);
                        } else {
                          _equipment.remove(eq);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LimitationDetailEditor extends StatelessWidget {
  const _LimitationDetailEditor({
    required this.limitation,
    required this.onChanged,
  });

  final PhysicalLimitation limitation;
  final ValueChanged<PhysicalLimitation> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: VitalityColors.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VitalityColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            limitation.region,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: VitalityColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: limitation.issueType,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: const [
                    'Injury',
                    'Joint stiffness',
                    'Discomfort',
                    'Mobility restriction',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      onChanged(
                        PhysicalLimitation(
                          region: limitation.region,
                          issueType: v,
                          duration: limitation.duration,
                          notes: limitation.notes,
                        ),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: limitation.duration,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Duration',
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  items: const [
                    '< 1 month',
                    '1–6 months',
                    '6–12 months',
                    '1–3 years',
                    '3+ years',
                  ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      onChanged(
                        PhysicalLimitation(
                          region: limitation.region,
                          issueType: limitation.issueType,
                          duration: v,
                          notes: limitation.notes,
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.multiSelect = false,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? VitalityColors.primaryTint
              : VitalityColors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? VitalityColors.primary : VitalityColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? (multiSelect
                      ? Icons.check_box_rounded
                      : Icons.radio_button_checked_rounded)
                  : (multiSelect
                      ? Icons.check_box_outline_blank_rounded
                      : Icons.radio_button_off_rounded),
              color: selected
                  ? VitalityColors.primary
                  : VitalityColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: selected
                          ? VitalityColors.primary
                          : VitalityColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: VitalityColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
