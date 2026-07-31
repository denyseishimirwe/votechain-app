import 'package:shared_preferences/shared_preferences.dart';

/// Local preferences for VoteChain (Nathanaella module / demo).
class PreferencesService {
  PreferencesService._();
  static final PreferencesService instance = PreferencesService._();

  static const _keyRememberEmail = 'remember_email';
  static const _keySavedEmail = 'saved_email';
  static const _keySaveReceiptsLocally = 'save_receipts_locally';
  static const _keyLastReceiptHash = 'last_receipt_hash';
  static const _keyCompactHome = 'compact_home_list';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<bool> getRememberEmail() async =>
      (await _prefs).getBool(_keyRememberEmail) ?? false;

  Future<void> setRememberEmail(bool value) async {
    final p = await _prefs;
    await p.setBool(_keyRememberEmail, value);
    if (!value) await p.remove(_keySavedEmail);
  }

  Future<String?> getSavedEmail() async => (await _prefs).getString(_keySavedEmail);

  Future<void> setSavedEmail(String email) async {
    await (await _prefs).setString(_keySavedEmail, email);
  }

  Future<bool> getSaveReceiptsLocally() async =>
      (await _prefs).getBool(_keySaveReceiptsLocally) ?? true;

  Future<void> setSaveReceiptsLocally(bool value) async {
    await (await _prefs).setBool(_keySaveReceiptsLocally, value);
  }

  Future<String?> getLastReceiptHash() async =>
      (await _prefs).getString(_keyLastReceiptHash);

  Future<void> setLastReceiptHash(String hash) async {
    await (await _prefs).setString(_keyLastReceiptHash, hash);
  }

  Future<bool> getCompactHome() async =>
      (await _prefs).getBool(_keyCompactHome) ?? false;

  Future<void> setCompactHome(bool value) async {
    await (await _prefs).setBool(_keyCompactHome, value);
  }
}
