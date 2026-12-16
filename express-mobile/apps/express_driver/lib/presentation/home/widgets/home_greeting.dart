import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/auth/account.dart';
import '../../../l10n/l10n_x.dart';
import '../../session/bloc/session_bloc.dart';
import '../../session/bloc/session_state.dart';

/// Pastille en verre flottante : avatar et salutation.
class HomeGreeting extends StatelessWidget {
  /// Crée la pastille.
  const HomeGreeting({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, Account?>(
        selector: (state) => state.account,
        builder: (context, account) => Align(
          alignment: Alignment.centerLeft,
          child: AppGlass(
            overMap: true,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s2,
              AppSpacing.s2,
              AppSpacing.s4,
              AppSpacing.s2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppAvatar(initials: account?.initials ?? '', size: 36),
                const SizedBox(width: AppSpacing.s3),
                Flexible(
                  child: Text(
                    context.l10n.homeGreeting(account?.firstName ?? ''),
                    style: context.text.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
