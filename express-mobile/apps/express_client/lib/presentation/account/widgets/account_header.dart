import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/auth/account.dart';

/// En-tête du compte : avatar, nom et téléphone.
class AccountHeader extends StatelessWidget {
  /// Crée l'en-tête.
  const AccountHeader({required this.account, super.key});

  /// Compte connecté.
  final Account? account;

  static const double _avatarSize = 72;

  @override
  Widget build(BuildContext context) {
    final fullName = '${account?.firstName ?? ''} ${account?.lastName ?? ''}';
    final phoneLine = '+225 ${formatCiPhone(account?.phone ?? '')}';
    return Row(
      children: [
        AppAvatar(initials: account?.initials ?? '', size: _avatarSize),
        const SizedBox(width: AppSpacing.s4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fullName, style: context.text.heading),
              Text(phoneLine, style: context.text.bodyMuted),
            ],
          ),
        ),
      ],
    );
  }
}
