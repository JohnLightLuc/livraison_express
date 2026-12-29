import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../l10n/l10n_x.dart';
import '../bloc/dispatch_bloc.dart';
import '../bloc/dispatch_event.dart';

/// Preuve de livraison exigée par Express : code du destinataire et/ou photo du colis.
class DeliveryProofSheet extends HookWidget {
  /// Crée le panneau ; [onConfirm] reçoit le code saisi, le cas échéant.
  const DeliveryProofSheet({
    required this.requiresCode,
    required this.requiresPhoto,
    required this.onConfirm,
    super.key,
  });

  /// Vrai si le code du destinataire est exigé.
  final bool requiresCode;

  /// Vrai si la photo du colis est exigée.
  final bool requiresPhoto;

  /// Appelé à la confirmation, avec le code saisi (vide s'il n'est pas exigé).
  final ValueChanged<String> onConfirm;

  static const int _codeLength = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = useTextEditingController();
    final typed = useValueListenable(code);
    final photo = context.select((DispatchBloc b) => b.state.proofPhotoPath);
    final ready =
        (!requiresCode || typed.text.length == _codeLength) &&
        (!requiresPhoto || photo != null);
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
            if (requiresCode) ...[
              TextField(
                controller: code,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: _codeLength,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(labelText: l10n.proofCodeLabel),
              ),
              const SizedBox(height: AppSpacing.s2),
            ],
            if (requiresPhoto) ...[
              AppButton(
                label: photo == null ? l10n.proofPhotoAdd : l10n.proofPhotoDone,
                variant: AppButtonVariant.secondary,
                onPressed: () => context.read<DispatchBloc>().add(
                  const DispatchProofPhotoRequested(),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
            ],
            AppButton(
              label: l10n.jobConfirmDelivery,
              onPressed: ready
                  ? () {
                      Navigator.of(context).pop();
                      onConfirm(code.text);
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
