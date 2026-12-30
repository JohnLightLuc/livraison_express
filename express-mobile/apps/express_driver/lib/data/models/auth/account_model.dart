import 'driver_document_model.dart';

/// Compte tel que renvoyé par l'API (ou son simulacre).
final class AccountModel {
  /// Crée un modèle de compte.
  const AccountModel({
    required this.id,
    required this.phone,
    required this.statusCode,
    this.firstName = '',
    this.lastName = '',
    this.zoneCode,
    this.vehicleCode,
    this.blockReason,
    this.token,
    this.agencyCode,
    this.documents = const [],
  });

  /// Identifiant.
  final String id;

  /// Numéro (10 chiffres).
  final String phone;

  /// Code du statut (`active`, `pending`, `blocked`).
  final String statusCode;

  /// Prénom.
  final String firstName;

  /// Nom de famille.
  final String lastName;

  /// Code de la zone de travail.
  final String? zoneCode;

  /// Code du véhicule.
  final String? vehicleCode;

  /// Motif de blocage.
  final String? blockReason;

  /// Jeton d'accès à l'API (absent avec les simulacres).
  final String? token;

  /// Code livreur, à donner pour une recharge par appel (absent avec les simulacres).
  final String? agencyCode;

  /// Documents envoyés et leur état de vérification.
  final List<DriverDocumentModel> documents;

  /// Copie avec modifications.
  AccountModel copyWith({
    String? statusCode,
    String? firstName,
    String? lastName,
    String? zoneCode,
    String? vehicleCode,
    List<DriverDocumentModel>? documents,
  }) => AccountModel(
    id: id,
    phone: phone,
    statusCode: statusCode ?? this.statusCode,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    zoneCode: zoneCode ?? this.zoneCode,
    vehicleCode: vehicleCode ?? this.vehicleCode,
    blockReason: blockReason,
    token: token,
    agencyCode: agencyCode,
    documents: documents ?? this.documents,
  );

  /// Même compte, avec le jeton d'accès [value].
  AccountModel withToken(String value) => AccountModel(
    id: id,
    phone: phone,
    statusCode: statusCode,
    firstName: firstName,
    lastName: lastName,
    zoneCode: zoneCode,
    vehicleCode: vehicleCode,
    blockReason: blockReason,
    token: value,
    agencyCode: agencyCode,
    documents: documents,
  );

  /// Compte relu depuis le stockage local.
  factory AccountModel.fromJson(Map<String, dynamic> json) => AccountModel(
    id: json['id'] as String,
    phone: json['phone'] as String,
    statusCode: json['status'] as String,
    firstName: json['first_name'] as String? ?? '',
    lastName: json['last_name'] as String? ?? '',
    zoneCode: json['zone'] as String?,
    vehicleCode: json['vehicle'] as String?,
    blockReason: json['block_reason'] as String?,
    token: json['token'] as String?,
    agencyCode: json['agency_code'] as String?,
    documents: [
      for (final document in json['documents'] as List<dynamic>? ?? const [])
        DriverDocumentModel.fromJson(document as Map<String, dynamic>),
    ],
  );

  /// Forme enregistrée dans le stockage local.
  Map<String, dynamic> toJson() => {
    'id': id,
    'phone': phone,
    'status': statusCode,
    'first_name': firstName,
    'last_name': lastName,
    'zone': zoneCode,
    'vehicle': vehicleCode,
    'block_reason': blockReason,
    'token': token,
    'agency_code': agencyCode,
    'documents': [for (final document in documents) document.toJson()],
  };
}
