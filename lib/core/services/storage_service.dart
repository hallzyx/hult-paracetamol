import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Servicio de almacenamiento local usando SharedPreferences
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // Keys
  static const _keyGamificationProfile = 'gamification_profile';
  static const _keySearchHistory = 'search_history';
  static const _keyReserveHistory = 'reserve_history';
  static const _keyValidationHistory = 'validation_history';
  static const _keyUserPreferences = 'user_preferences';
  static const _keyOnboardingComplete = 'onboarding_complete';
  static const _keySelectedInsurance = 'selected_insurance';

  // ==================== GAMIFICATION ====================

  /// Guarda el perfil de gamificación
  Future<bool> saveGamificationProfile(Map<String, dynamic> profile) async {
    return _prefs.setString(_keyGamificationProfile, jsonEncode(profile));
  }

  /// Obtiene el perfil de gamificación
  Map<String, dynamic>? getGamificationProfile() {
    final json = _prefs.getString(_keyGamificationProfile);
    if (json == null) return null;
    return jsonDecode(json) as Map<String, dynamic>;
  }

  // ==================== HISTORIAL DE BÚSQUEDAS ====================

  /// Guarda una búsqueda en el historial
  Future<bool> addSearchToHistory(Map<String, dynamic> search) async {
    final history = getSearchHistory();
    // Limitar a 50 búsquedas
    if (history.length >= 50) {
      history.removeLast();
    }
    history.insert(0, search);
    return _prefs.setString(_keySearchHistory, jsonEncode(history));
  }

  /// Obtiene el historial de búsquedas
  List<Map<String, dynamic>> getSearchHistory() {
    final json = _prefs.getString(_keySearchHistory);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  /// Limpia el historial de búsquedas
  Future<bool> clearSearchHistory() async {
    return _prefs.remove(_keySearchHistory);
  }

  // ==================== HISTORIAL DE RESERVAS ====================

  /// Guarda una reserva en el historial
  Future<bool> addReserveToHistory(Map<String, dynamic> reserve) async {
    final history = getReserveHistory();
    history.insert(0, reserve);
    return _prefs.setString(_keyReserveHistory, jsonEncode(history));
  }

  /// Obtiene el historial de reservas
  List<Map<String, dynamic>> getReserveHistory() {
    final json = _prefs.getString(_keyReserveHistory);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  // ==================== HISTORIAL DE VALIDACIONES ====================

  /// Guarda una validación en el historial
  Future<bool> addValidationToHistory(Map<String, dynamic> validation) async {
    final history = getValidationHistory();
    history.insert(0, validation);
    return _prefs.setString(_keyValidationHistory, jsonEncode(history));
  }

  /// Obtiene el historial de validaciones
  List<Map<String, dynamic>> getValidationHistory() {
    final json = _prefs.getString(_keyValidationHistory);
    if (json == null) return [];
    final list = jsonDecode(json) as List;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  // ==================== PREFERENCIAS DE USUARIO ====================

  /// Guarda las preferencias del usuario
  Future<bool> saveUserPreferences(Map<String, dynamic> prefs) async {
    return _prefs.setString(_keyUserPreferences, jsonEncode(prefs));
  }

  /// Obtiene las preferencias del usuario
  Map<String, dynamic> getUserPreferences() {
    final json = _prefs.getString(_keyUserPreferences);
    if (json == null) {
      return {
        'darkMode': false,
        'language': 'es',
        'notificationsEnabled': true,
        'locationEnabled': true,
      };
    }
    return jsonDecode(json) as Map<String, dynamic>;
  }

  /// Actualiza una preferencia específica
  Future<bool> updatePreference(String key, dynamic value) async {
    final prefs = getUserPreferences();
    prefs[key] = value;
    return saveUserPreferences(prefs);
  }

  // ==================== ONBOARDING ====================

  /// Marca el onboarding como completado
  Future<bool> setOnboardingComplete(bool complete) async {
    return _prefs.setBool(_keyOnboardingComplete, complete);
  }

  /// Verifica si el onboarding está completado
  bool isOnboardingComplete() {
    return _prefs.getBool(_keyOnboardingComplete) ?? false;
  }

  // ==================== SEGURO SELECCIONADO ====================

  /// Guarda el seguro seleccionado
  Future<bool> saveSelectedInsurance(Map<String, dynamic> insurance) async {
    return _prefs.setString(_keySelectedInsurance, jsonEncode(insurance));
  }

  /// Obtiene el seguro seleccionado
  Map<String, dynamic>? getSelectedInsurance() {
    final json = _prefs.getString(_keySelectedInsurance);
    if (json == null) return null;
    return jsonDecode(json) as Map<String, dynamic>;
  }

  /// Elimina el seguro seleccionado
  Future<bool> clearSelectedInsurance() async {
    return _prefs.remove(_keySelectedInsurance);
  }

  // ==================== UTILS ====================

  /// Limpia todos los datos almacenados
  Future<bool> clearAll() async {
    return _prefs.clear();
  }
}

/// Provider para SharedPreferences (debe inicializarse en main)
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be initialized in main()');
});

/// Provider para StorageService
final storageServiceProvider = Provider<StorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StorageService(prefs);
});
