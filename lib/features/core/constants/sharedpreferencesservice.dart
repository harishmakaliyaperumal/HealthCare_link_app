// lib/services/shared_preferences_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static SharedPreferencesService? _instance;
  static SharedPreferences? _preferences;

  static const String _keyJwt = 'jwt';
  static const String _keyToken = 'token';
  static const String _keyUserId = 'user_id';
  static const String _keyHospitalId = 'hospital_id';
  static const String _keyUserType = 'user_type';
  static const String _keyHospitalName = 'hospital_name';
  static const String _keyEmailId = 'email_id';

  SharedPreferencesService._();

  static Future<SharedPreferencesService> getInstance() async {
    _instance ??= SharedPreferencesService._();
    _preferences ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Save login data
  Future<void> saveLoginData(Map<String, dynamic> loginData) async {
    await _preferences!.setString(_keyJwt, loginData['jwt'] ?? '');
    await _preferences!.setString(_keyToken, loginData['token'] ?? '');

    if (loginData['id'] != null) {
      await _preferences!.setInt(_keyUserId, loginData['id']);
    }

    if (loginData['hospitalId'] != null) {
      await _preferences!.setInt(_keyHospitalId, loginData['hospitalId']);
    }

    await _preferences!.setString(_keyUserType, loginData['userType'] ?? '');
    await _preferences!.setString(_keyHospitalName, loginData['hospitalName'] ?? '');
    await _preferences!.setString(_keyEmailId, loginData['emailId'] ?? '');
  }

  // Get individual values
  String? getJwt() => _preferences!.getString(_keyJwt);
  String? getToken() => _preferences!.getString(_keyToken);
  int? getUserId() => _preferences!.getInt(_keyUserId);
  int? getHospitalId() => _preferences!.getInt(_keyHospitalId);
  String? getUserType() => _preferences!.getString(_keyUserType);
  String? getHospitalName() => _preferences!.getString(_keyHospitalName);
  String? getEmailId() => _preferences!.getString(_keyEmailId);

  // Get all user data
  Map<String, dynamic> getUserData() {
    return {
      'jwt': getJwt(),
      'token': getToken(),
      'user_id': getUserId(),
      'hospital_id': getHospitalId(),
      'user_type': getUserType(),
      'hospital_name': getHospitalName(),
      'email_id': getEmailId(),
    };
  }

  // Check if user is logged in
  bool isLoggedIn() {
    final jwt = getJwt();
    final token = getToken();
    return jwt != null && jwt.isNotEmpty && token != null && token.isNotEmpty;
  }

  // Clear all data (logout)
  Future<void> clearAllData() async {
    await _preferences!.clear();
  }

  // Clear specific keys
  Future<void> clearKey(String key) async {
    await _preferences!.remove(key);
  }
}