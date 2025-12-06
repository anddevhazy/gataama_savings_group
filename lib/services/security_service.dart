import './supabase_service.dart';

class SecurityService {
  final SupabaseService _supabaseService = SupabaseService.instance;

  // ==================== Authentication Settings ====================

  Future<List<Map<String, dynamic>>> getUserAuthSettings(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('user_auth_settings')
          .select()
          .eq('user_id', userId)
          .order('is_primary', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch auth settings: $e');
    }
  }

  Future<Map<String, dynamic>> enableAuthMethod({
    required String userId,
    required String authMethod,
    bool isPrimary = false,
    String? backupPinHash,
    Map<String, dynamic>? deviceInfo,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'auth_method': authMethod,
        'is_enabled': true,
        'is_primary': isPrimary,
        'backup_pin_hash': backupPinHash,
        'device_info': deviceInfo ?? {},
        'enrolled_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabaseService.client
          .from('user_auth_settings')
          .upsert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to enable auth method: $e');
    }
  }

  Future<void> disableAuthMethod(String userId, String authMethod) async {
    try {
      await _supabaseService.client
          .from('user_auth_settings')
          .update({'is_enabled': false})
          .eq('user_id', userId)
          .eq('auth_method', authMethod);
    } catch (e) {
      throw Exception('Failed to disable auth method: $e');
    }
  }

  // ==================== Compliance Management ====================

  Future<List<Map<String, dynamic>>> getUserCompliance(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('user_compliance')
          .select()
          .eq('user_id', userId)
          .order('compliance_score', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch compliance data: $e');
    }
  }

  Future<int> updateComplianceScore(String userId, String standard) async {
    try {
      final response =
          await _supabaseService.client.rpc('update_compliance_score', params: {
        'p_user_id': userId,
        'p_standard': standard,
      });

      return response as int;
    } catch (e) {
      throw Exception('Failed to update compliance score: $e');
    }
  }

  // ==================== GDPR Consent Management ====================

  Future<List<Map<String, dynamic>>> getGDPRConsents(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('gdpr_consents')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch GDPR consents: $e');
    }
  }

  Future<Map<String, dynamic>> grantConsent({
    required String userId,
    required String consentType,
    String? ipAddress,
    String? userAgent,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'consent_type': consentType,
        'is_granted': true,
        'granted_at': DateTime.now().toIso8601String(),
        'ip_address': ipAddress,
        'user_agent': userAgent,
      };

      final response = await _supabaseService.client
          .from('gdpr_consents')
          .upsert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to grant consent: $e');
    }
  }

  Future<void> revokeConsent(String userId, String consentType) async {
    try {
      await _supabaseService.client
          .from('gdpr_consents')
          .update({
            'is_granted': false,
            'revoked_at': DateTime.now().toIso8601String(),
          })
          .eq('user_id', userId)
          .eq('consent_type', consentType);
    } catch (e) {
      throw Exception('Failed to revoke consent: $e');
    }
  }

  // ==================== Blockchain Wallet Management ====================

  Future<List<Map<String, dynamic>>> getBlockchainWallets(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('blockchain_wallets')
          .select()
          .eq('user_id', userId)
          .order('is_primary', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch blockchain wallets: $e');
    }
  }

  Future<Map<String, dynamic>> addBlockchainWallet({
    required String userId,
    required String network,
    required String walletAddress,
    String? walletName,
    bool isPrimary = false,
    String? encryptedPrivateKey,
    bool isHardwareWallet = false,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'network': network,
        'wallet_address': walletAddress,
        'wallet_name': walletName,
        'is_primary': isPrimary,
        'encrypted_private_key': encryptedPrivateKey,
        'is_hardware_wallet': isHardwareWallet,
      };

      final response = await _supabaseService.client
          .from('blockchain_wallets')
          .insert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to add blockchain wallet: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getWalletTransactions(
      String walletId) async {
    try {
      final response = await _supabaseService.client
          .from('blockchain_transactions')
          .select()
          .eq('wallet_id', walletId)
          .order('timestamp', ascending: false)
          .limit(50);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch wallet transactions: $e');
    }
  }

  // ==================== AI Assistant ====================

  Future<String> createAIConversation(String userId, String title) async {
    try {
      final data = {
        'user_id': userId,
        'conversation_title': title,
      };

      final response = await _supabaseService.client
          .from('ai_conversations')
          .insert(data)
          .select()
          .single();

      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to create AI conversation: $e');
    }
  }

  Future<Map<String, dynamic>> sendAIMessage({
    required String conversationId,
    required String messageText,
    required bool isUserMessage,
  }) async {
    try {
      final data = {
        'conversation_id': conversationId,
        'message_text': messageText,
        'is_user_message': isUserMessage,
      };

      final response = await _supabaseService.client
          .from('ai_messages')
          .insert(data)
          .select()
          .single();

      // Update conversation message count
      await _supabaseService.client.from('ai_conversations').update({
        'last_message_at': DateTime.now().toIso8601String(),
        'message_count': _supabaseService.client
            .from('ai_messages')
            .select()
            .eq('conversation_id', conversationId)
            .count(),
      }).eq('id', conversationId);

      return response;
    } catch (e) {
      throw Exception('Failed to send AI message: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAIConversationMessages(
      String conversationId) async {
    try {
      final response = await _supabaseService.client
          .from('ai_messages')
          .select()
          .eq('conversation_id', conversationId)
          .order('timestamp', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch AI messages: $e');
    }
  }

  // ==================== Regulatory Reports ====================

  Future<List<Map<String, dynamic>>> getRegulatoryReports(String userId) async {
    try {
      final response = await _supabaseService.client
          .from('regulatory_reports')
          .select()
          .eq('user_id', userId)
          .order('generated_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch regulatory reports: $e');
    }
  }

  Future<Map<String, dynamic>> generateRegulatoryReport({
    required String userId,
    required String reportType,
    required DateTime periodStart,
    required DateTime periodEnd,
    required Map<String, dynamic> reportData,
  }) async {
    try {
      final data = {
        'user_id': userId,
        'report_type': reportType,
        'reporting_period_start': periodStart.toIso8601String(),
        'reporting_period_end': periodEnd.toIso8601String(),
        'report_data': reportData,
      };

      final response = await _supabaseService.client
          .from('regulatory_reports')
          .insert(data)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to generate regulatory report: $e');
    }
  }

  // ==================== Audit Trails ====================

  Future<List<Map<String, dynamic>>> getAuditTrails(String userId,
      {int limit = 100}) async {
    try {
      final response = await _supabaseService.client
          .from('audit_trails')
          .select()
          .eq('user_id', userId)
          .order('timestamp', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('Failed to fetch audit trails: $e');
    }
  }
}
