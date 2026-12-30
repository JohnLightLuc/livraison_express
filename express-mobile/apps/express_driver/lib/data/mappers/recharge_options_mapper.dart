import '../../domain/entities/recharge/deposit_number.dart';
import '../../domain/entities/recharge/online_recharge.dart';
import '../../domain/entities/recharge/payment_method.dart';
import '../../domain/entities/recharge/recharge_options.dart';
import '../models/config/driver_config_model.dart';

/// Convertit les réglages du serveur en moyens de recharge.
abstract final class RechargeOptionsMapper {
  /// Moyens de recharge de [model].
  static RechargeOptions toEntity(DriverConfigModel model) {
    final online = model.online;
    return RechargeOptions(
      depositNumbers: [
        for (final n in model.depositNumbers)
          DepositNumber(label: n.label, number: n.number),
      ],
      online: online == null
          ? null
          : OnlineRecharge(
              minimum: online.min,
              maximum: online.max,
              methods: [
                for (final m in online.methods)
                  PaymentMethod(id: m.id, label: m.label),
              ],
            ),
    );
  }
}
