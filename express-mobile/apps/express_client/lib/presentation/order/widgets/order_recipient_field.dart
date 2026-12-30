import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../domain/entities/order/order_form_error.dart';
import '../../../l10n/l10n_x.dart';
import '../bloc/order_bloc.dart';
import '../bloc/order_event.dart';

/// Numéro du destinataire : saisi, ou choisi dans le répertoire du téléphone.
class OrderRecipientField extends HookWidget {
  /// Crée le champ.
  const OrderRecipientField({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderBloc>();
    final phone = context.select((OrderBloc b) => b.state.recipientPhone);
    final isInvalid = context.select(
      (OrderBloc b) => b.state.errors.contains(OrderFormError.recipientInvalid),
    );
    final controller = useTextEditingController(text: phone);
    useEffect(() {
      // Numéro venu du répertoire ; à la frappe, le texte est déjà le même.
      if (controller.text != phone) controller.text = phone;
      return null;
    }, [phone]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: l10n.orderRecipientLabel,
          hintText: l10n.orderRecipientHint,
          controller: controller,
          keyboardType: TextInputType.phone,
          errorText: isInvalid ? l10n.orderErrorRecipient : null,
          onChanged: (v) => bloc.add(OrderRecipientChanged(v)),
        ),
        const SizedBox(height: AppSpacing.s3),
        AppButton(
          label: l10n.orderRecipientFromContacts,
          leading: AppIcons.profile,
          variant: AppButtonVariant.secondary,
          onPressed: () {
            FocusScope.of(context).unfocus();
            bloc.add(const OrderContactRequested());
          },
        ),
      ],
    );
  }
}
