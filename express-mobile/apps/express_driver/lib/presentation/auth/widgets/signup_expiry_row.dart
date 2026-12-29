import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../l10n/l10n_x.dart';

/// Date d'expiration d'un document : à renseigner ou à modifier au tap.
class SignupExpiryRow extends StatelessWidget {
  /// Crée la ligne ; [date] est la date déjà saisie, si elle existe.
  const SignupExpiryRow({
    required this.date,
    required this.onPicked,
    super.key,
  });

  /// Date d'expiration saisie, ou `null`.
  final DateTime? date;

  /// Appelé avec la date choisie.
  final ValueChanged<DateTime> onPicked;

  static const int _maxYears = 15;

  Future<void> _pick(BuildContext context) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + _maxYears),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    final chosen = date;
    final label = chosen == null
        ? l10n.signupExpiryAdd
        : l10n.signupExpiryValue(
            MaterialLocalizations.of(context).formatShortDate(chosen),
          );
    return AppPressable(
      onPressed: () => _pick(context),
      semanticLabel: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        child: Row(
          children: [
            Icon(
              AppIcons.calendar,
              size: 18,
              color: chosen == null ? tokens.danger : tokens.brand,
            ),
            const SizedBox(width: AppSpacing.s2),
            Text(
              label,
              style: context.text.bodySm.copyWith(
                color: chosen == null ? tokens.danger : tokens.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
