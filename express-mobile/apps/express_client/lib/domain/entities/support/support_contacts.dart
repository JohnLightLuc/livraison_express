import 'package:equatable/equatable.dart';

/// Coordonnées de l'équipe Express, réglées sur le serveur ; `null` si non renseignées.
final class SupportContacts extends Equatable {
  /// Crée les coordonnées.
  const SupportContacts({this.phone, this.whatsapp, this.email, this.hours});

  /// Numéro à appeler, au format international.
  final String? phone;

  /// Numéro WhatsApp, sans « + » ni espaces.
  final String? whatsapp;

  /// Adresse de courriel.
  final String? email;

  /// Horaires, en toutes lettres.
  final String? hours;

  @override
  List<Object?> get props => [phone, whatsapp, email, hours];
}
