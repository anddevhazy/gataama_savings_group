import './supabase_service.dart';

/// Service for managing biometric authentication and security features
class BiometricAuthService {
  final _client = SupabaseService.instance.client;

  /// Get user's biometric auth settings
  Future<List<dynamic>> getBiometricSettings() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('biometric_auth_settings')
          .select()
          .eq('user_id', userId)
          .order('is_primary_method', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch biometric settings: $error');
    }
  }

  /// Enable/disable biometric method
  Future<void> toggleBiometricMethod(String settingId, bool enabled) async {
    try {
      await _client.from('biometric_auth_settings').update({
        'status': enabled ? 'active' : 'inactive',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', settingId);
    } catch (error) {
      throw Exception('Failed to toggle biometric method: $error');
    }
  }

  /// Add new biometric method
  Future<void> addBiometricMethod({
    required String methodType,
    String? deviceId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _client.from('biometric_auth_settings').insert({
        'user_id': userId,
        'method_type': methodType,
        'status': 'pending_setup',
        'device_id': deviceId,
      });
    } catch (error) {
      throw Exception('Failed to add biometric method: $error');
    }
  }

  /// Update biometric method status after enrollment
  Future<void> completeBiometricEnrollment(String settingId) async {
    try {
      await _client.from('biometric_auth_settings').update({
        'status': 'active',
        'enrollment_date': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', settingId);
    } catch (error) {
      throw Exception('Failed to complete enrollment: $error');
    }
  }

  /// Record authentication attempt in audit log
  Future<void> logAuthenticationAttempt({
    required String eventType,
    required String? biometricMethod,
    required bool success,
    Map<String, dynamic>? deviceInfo,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('security_audit_log').insert({
        'user_id': userId,
        'event_type': eventType,
        'biometric_method': biometricMethod,
        'success': success,
        'device_info': deviceInfo ?? {},
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (error) {
      print('Failed to log authentication attempt: $error');
    }
  }

  /// Get security audit history
  Future<List<dynamic>> getSecurityAuditLog({int limit = 50}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('security_audit_log')
          .select()
          .eq('user_id', userId)
          .order('timestamp', ascending: false)
          .limit(limit);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch security audit log: $error');
    }
  }

  /// Update biometric method sensitivity
  Future<void> updateSensitivity(String settingId, double sensitivity) async {
    try {
      await _client.from('biometric_auth_settings').update({
        'sensitivity_level': sensitivity,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', settingId);
    } catch (error) {
      throw Exception('Failed to update sensitivity: $error');
    }
  }

  /// Set primary authentication method
  Future<void> setPrimaryMethod(String settingId) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _client
          .from('biometric_auth_settings')
          .update({'is_primary_method': false}).eq('user_id', userId);

      await _client.from('biometric_auth_settings').update({
        'is_primary_method': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', settingId);
    } catch (error) {
      throw Exception('Failed to set primary method: $error');
    }
  }

  /// Increment success/failure count
  Future<void> recordAuthenticationResult(
      String settingId, bool success) async {
    try {
      final field = success ? 'success_count' : 'failure_count';
      final current = await _client
          .from('biometric_auth_settings')
          .select(field)
          .eq('id', settingId)
          .single();

      await _client.from('biometric_auth_settings').update({
        field: (current[field] ?? 0) + 1,
        'last_used_date': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', settingId);
    } catch (error) {
      throw Exception('Failed to record authentication result: $error');
    }
  }
}
