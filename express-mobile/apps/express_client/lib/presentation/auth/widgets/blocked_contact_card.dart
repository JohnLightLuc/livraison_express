import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/support/support_contacts.dart';
import '../../../l10n/l10n_x.dart';
import '../../support/bloc/support_bloc.dart';
import '../../support/bloc/support_state.dart';
import 'blocked_info_card.dart';

/// Numéro, courriel et horaires d'Express, une fois connus ; rien sinon.
class BlockedContactCard extends StatelessWidget {
  /// Crée la carte.
  const BlockedContactCard({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SupportBloc, SupportState, SupportContacts?>(
        selector: (state) => state.contacts,
        builder: (context, contacts) {
          final phone = contacts?.phone;
          final email = contacts?.email;
          final value = phone != null ? displayCiPhone(phone) : email;
          if (value == null) return const SizedBox.shrink();
          final details = [
            if (phone != null) ?email,
            ?contacts?.hours,
          ].join(' · ');
          return BlockedInfoCard(
            label: context.l10n.blockedContactTitle,
            value: value,
            detail: details.isEmpty ? null : details,
          );
        },
      );
}
