import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/vitality_theme.dart';
import '../../core/widgets/apple_music_components.dart';
import '../../state/vitality_providers.dart';

class NourishTab extends ConsumerWidget {
  const NourishTab({super.key});

  static const _upcomingFeatures = [
    'Personalised nutritional insights.',
    'Indian diet-based food suggestions.',
    'Protein and fibre guidance.',
    'Balanced meal recommendations.',
    'Hydration guidance.',
    'Age-appropriate nutritional information.',
    'Vegetarian and non-vegetarian food options.',
    'Regional Indian food recommendations.',
    'Food nutrient information.',
    'Daily nutrition tracking.',
  ];

  static const _indianMealCards = [
    (
      title: 'Balanced Indian Thali',
      subtitle: 'Dal, seasonal sabzi, curd & whole-grain rotis',
      asset: 'assets/illustrations/nutrition/thali.svg',
    ),
    (
      title: 'Idli & Vegetable Sambar',
      subtitle: 'Light fermented grains with lentil protein',
      asset: 'assets/illustrations/nutrition/idli_sambar.svg',
    ),
    (
      title: 'Sprouts & Chana Bowl',
      subtitle: 'Plant protein & dietary fibre boost',
      asset: 'assets/illustrations/nutrition/sprouts_bowl.svg',
    ),
    (
      title: 'Dal & Millet Roti',
      subtitle: 'Complex carbohydrates & iron-rich pulses',
      asset: 'assets/illustrations/nutrition/dal_roti.svg',
    ),
    (
      title: 'Spiced Chaas Hydration',
      subtitle: 'Cooling hydration & probiotics after movement',
      asset: 'assets/illustrations/nutrition/hydration_chaas.svg',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        EditorialHeader(
          eyebrow: strings.tr('tab_nourish'),
          title: 'NOURISH',
          subtitle: strings.tr('nourish_subtitle'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            color: VitalityColors.secondary,
            borderColor: VitalityColors.primary,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VitalityBadge(
                  label: strings.tr('coming_soon'),
                  backgroundColor: VitalityColors.surface,
                ),
                const SizedBox(height: 12),
                Text(
                  strings.tr('nourish_headline'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.tr('nourish_intro'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: VitalityColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      color: VitalityColors.surface,
                      padding: const EdgeInsets.all(8),
                      child: SvgPicture.asset(
                        'assets/illustrations/nutrition/thali.svg',
                        height: 156,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionHeading(title: 'Indian Everyday Meal Previews'),
        SizedBox(
          height: 184,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _indianMealCards.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, idx) {
              final item = _indianMealCards[idx];
              return SizedBox(
                width: 175,
                child: VitalityCard(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SvgPicture.asset(
                          item.asset,
                          height: 98,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: VitalityColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SectionHeading(title: 'Planned Features'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: VitalityCard(
            child: Column(
              children: List.generate(_upcomingFeatures.length, (i) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: VitalityColors.secondary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: VitalityColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _upcomingFeatures[i],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < _upcomingFeatures.length - 1) const Divider(),
                  ],
                );
              }),
            ),
          ),
        ),
      ],
    );
  }
}
