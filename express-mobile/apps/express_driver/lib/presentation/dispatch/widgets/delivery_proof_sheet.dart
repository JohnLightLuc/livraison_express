import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/dispatch_bloc.dart';
import '../bloc/dispatch_event.dart';

/// Preuve de livraison : code du destinataire et photo du colis (facultatifs côté appli).
class DeliveryProofSheet extends HookWidget {
  /// Crée le panneau ; [onConfirm] reçoit le code saisi, le cas échéant.
  const DeliveryProofSheet({required this.onConfirm, super.key});

  /// Appelé à la confirmation, avec le code saisi (peut être vide).
  final ValueChanged<String> onConfirm;

  static const int _codeLength = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = useTextEditingController();
    final photo = context.select((DispatchBloc b) => b.state.proofPhotoPath);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.gutter,
          AppSpacing.gutter + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.proofTitle, style: context.text.heading),
            const SizedBox(height: AppSpacing.s4),
            TextField(
              controller: code,
              keyboardType: TextInputType.number,
              maxLength: _codeLength,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(labelText: l10n.proofCodeLabel),
            ),
            const SizedBox(height: AppSpacing.s2),
            AppButton(
              label: photo == null ? l10n.proofPhotoAdd : l10n.proofPhotoDone,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.read<DispatchBloc>().add(
                const DispatchProofPhotoRequested(),
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            AppButton(
              label: l10n.jobConfirmDelivery,
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm(code.text);
              },
            ),
          ],
        ),
      ),
    );
  }
}
