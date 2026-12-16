import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/settings/theme_preference.dart';
import '../../../l10n/l10n_x.dart';
import '../../common/theme_preference_x.dart';
import '../bloc/theme_bloc.dart';
import '../bloc/theme_event.dart';
import '../bloc/theme_state.dart';

/// Choix de l'apparence : automatique, clair ou sombre.
class ThemePreferenceSection extends StatelessWidget {
  /// Crée la section.
  const ThemePreferenceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsAppearance.toUpperCase(),
            style: context.text.caption,
          ),
          const SizedBox(height: AppSpacing.s3),
          Wrap(
            spacing: AppSpacing.s2,
            runSpacing: AppSpacing.s2,
            children: [
              for (final preference in ThemePreference.values)
                AppChoiceChip(
                  label: preference.label(l10n),
                  selected: preference == state.preference,
                  onPressed: () => context.read<ThemeBloc>().add(
                    ThemePreferenceSelected(preference),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
