import 'package:core/core.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/job/wallet.dart';
import 'wallet_status.dart';

/// État de l'écran des gains.
final class WalletState extends Equatable {
  /// Crée un état.
  const WalletState({
    this.status = WalletStatus.loading,
    this.wallet,
    this.failure,
  });

  /// Phase courante.
  final WalletStatus status;

  /// Portefeuille courant.
  final Wallet? wallet;

  /// Échec du dernier appel.
  final Failure? failure;

  /// Copie ; [failure] retombe à `null` sauf s'il est fourni.
  WalletState copyWith({
    WalletStatus? status,
    Wallet? wallet,
    Failure? failure,
  }) => WalletState(
    status: status ?? this.status,
    wallet: wallet ?? this.wallet,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, wallet, failure];
}
