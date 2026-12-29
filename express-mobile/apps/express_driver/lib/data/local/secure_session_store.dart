import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

import '../models/auth/account_model.dart';
import 'session_store.dart';

/// Session conservée dans le trousseau de l'appareil (Keychain / Keystore).
@LazySingleton(as: SessionStore)
class SecureSessionStore implements SessionStore {
  /// Crée le stockage.
  SecureSessionStore(this._storage);

  static const String _key = 'express_driver_session';

  final FlutterSecureStorage _storage;

  @override
  Future<AccountModel?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return AccountModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      await _storage.delete(key: _key);
      return null;
    }
  }

  @override
  Future<void> write(AccountModel? account) => account == null
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: jsonEncode(account.toJson()));
}
