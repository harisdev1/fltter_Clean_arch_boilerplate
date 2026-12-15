import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class LocalStorage {
  LocalStorage(this._prefs);
  final SharedPreferencesAsync _prefs;

  Future<String?> read(String key) => _prefs.getString(key);
  Future<void> write(String key, String value) => _prefs.setString(key, value);
}
