import './supabase_service.dart';

class AccountManagementService {
  final client = SupabaseService.instance.client;

  // Connected Accounts Operations
  Future<List<Map<String, dynamic>>> getConnectedAccounts() async {
    try {
      final response = await client
          .from('connected_accounts')
          .select('*, oauth_connections(*)')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch connected accounts: $error');
    }
  }

  Future<Map<String, dynamic>> getAccountById(String accountId) async {
    try {
      final response = await client
          .from('connected_accounts')
          .select('*, oauth_connections(*)')
          .eq('id', accountId)
          .single();
      return response;
    } catch (error) {
      throw Exception('Failed to fetch account details: $error');
    }
  }

  Future<void> addConnectedAccount(Map<String, dynamic> accountData) async {
    try {
      await client.from('connected_accounts').insert(accountData);
    } catch (error) {
      throw Exception('Failed to add connected account: $error');
    }
  }

  Future<void> updateAccountStatus(String accountId, String status) async {
    try {
      await client.from('connected_accounts').update({
        'account_status': status,
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', accountId);
    } catch (error) {
      throw Exception('Failed to update account status: $error');
    }
  }

  Future<void> syncAccountBalance(String accountId, double balance) async {
    try {
      await client.from('connected_accounts').update({
        'balance': balance,
        'last_synced_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', accountId);
    } catch (error) {
      throw Exception('Failed to sync account balance: $error');
    }
  }

  Future<void> removeConnectedAccount(String accountId) async {
    try {
      await client.from('connected_accounts').delete().eq('id', accountId);
    } catch (error) {
      throw Exception('Failed to remove connected account: $error');
    }
  }

  // Transaction Operations
  Future<List<Map<String, dynamic>>> getAccountTransactions(
      {String? accountId, int limit = 50, int offset = 0}) async {
    try {
      var query = client
          .from('account_transactions')
          .select('*, connected_accounts(account_name, institution_name)');

      if (accountId != null) {
        query = query.eq('account_id', accountId);
      }

      final response = await query
          .order('transaction_date', ascending: false)
          .range(offset, offset + limit - 1);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch transactions: $error');
    }
  }

  Future<List<Map<String, dynamic>>> getTransactionsByCategory(
      String category, DateTime startDate, DateTime endDate) async {
    try {
      final response = await client
          .from('account_transactions')
          .select('*')
          .eq('category', category)
          .gte('transaction_date', startDate.toIso8601String())
          .lte('transaction_date', endDate.toIso8601String())
          .order('transaction_date', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch transactions by category: $error');
    }
  }

  Future<Map<String, double>> getSpendingByCategory(
      DateTime startDate, DateTime endDate) async {
    try {
      final response = await client
          .from('account_transactions')
          .select('category, amount')
          .gte('transaction_date', startDate.toIso8601String())
          .lte('transaction_date', endDate.toIso8601String())
          .lt('amount', 0);

      final transactions = List<Map<String, dynamic>>.from(response);
      final Map<String, double> categoryTotals = {};

      for (var transaction in transactions) {
        final category = transaction['category'] as String;
        final amount = (transaction['amount'] as num).abs().toDouble();
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
      }

      return categoryTotals;
    } catch (error) {
      throw Exception('Failed to calculate spending by category: $error');
    }
  }

  // OAuth Connection Operations
  Future<List<Map<String, dynamic>>> getOAuthConnections() async {
    try {
      final response = await client
          .from('oauth_connections')
          .select('*')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch OAuth connections: $error');
    }
  }

  Future<void> revokeOAuthConsent(String connectionId) async {
    try {
      await client.from('oauth_connections').update({
        'consent_status': 'revoked',
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', connectionId);
    } catch (error) {
      throw Exception('Failed to revoke OAuth consent: $error');
    }
  }

  // Currency Settings Operations
  Future<Map<String, dynamic>?> getCurrencySettings() async {
    try {
      final response =
          await client.from('currency_settings').select('*').maybeSingle();
      return response;
    } catch (error) {
      throw Exception('Failed to fetch currency settings: $error');
    }
  }

  Future<void> updateCurrencySettings(Map<String, dynamic> settings) async {
    try {
      final existing = await getCurrencySettings();

      if (existing == null) {
        await client.from('currency_settings').insert(settings);
      } else {
        await client.from('currency_settings').update({
          ...settings,
          'updated_at': DateTime.now().toIso8601String()
        }).eq('id', existing['id']);
      }
    } catch (error) {
      throw Exception('Failed to update currency settings: $error');
    }
  }

  // Account Insights Operations
  Future<List<Map<String, dynamic>>> getAccountInsights(
      {int limit = 10}) async {
    try {
      final response = await client
          .from('account_insights')
          .select('*')
          .order('created_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Failed to fetch account insights: $error');
    }
  }

  // Dashboard Statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final accounts = await getConnectedAccounts();
      final activeAccounts =
          accounts.where((a) => a['account_status'] == 'active').length;

      final totalBalance = accounts.fold<double>(
          0.0,
          (sum, account) =>
              sum + ((account['balance'] as num?)?.toDouble() ?? 0.0));

      final transactions = await getAccountTransactions(limit: 100);
      final recentTransactions = transactions.take(5).toList();

      return {
        'total_accounts': accounts.length,
        'active_accounts': activeAccounts,
        'total_balance': totalBalance,
        'recent_transactions_count': recentTransactions.length,
      };
    } catch (error) {
      throw Exception('Failed to fetch dashboard stats: $error');
    }
  }
}
