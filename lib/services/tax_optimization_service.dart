import './supabase_service.dart';

class TaxOptimizationService {
  final client = SupabaseService.instance.client;

  // Helper method to get current user's profile ID
  Future<int> _getCurrentUserId() async {
    final authUserId = client.auth.currentUser?.id;
    if (authUserId == null) throw Exception('User not authenticated');

    // Get profile ID from profiles table
    final response =
        await client.from('profiles').select('id').limit(1).single();

    return response['id'] as int;
  }

  // Fetch user's tax strategies
  Future<List<dynamic>> getTaxStrategies() async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('tax_strategies')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch tax strategies: $error');
    }
  }

  // Fetch tax harvesting opportunities
  Future<List<dynamic>> getTaxHarvestingOpportunities() async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('tax_harvesting')
          .select()
          .eq('user_id', userId)
          .eq('executed', false)
          .order('potential_tax_benefit', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch harvesting opportunities: $error');
    }
  }

  // Fetch tax documents
  Future<List<dynamic>> getTaxDocuments({int? taxYear}) async {
    try {
      final userId = await _getCurrentUserId();

      var query = client.from('tax_documents').select().eq('user_id', userId);

      if (taxYear != null) {
        query = query.eq('tax_year', taxYear);
      }

      final response = await query.order('upload_date', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch tax documents: $error');
    }
  }

  // Get tax savings summary
  Future<Map<String, dynamic>> getTaxSavingsSummary() async {
    try {
      final userId = await _getCurrentUserId();

      // Get active strategies total savings
      final strategiesData = await client
          .from('tax_strategies')
          .select('potential_savings')
          .eq('user_id', userId)
          .eq('status', 'active');

      double totalPotentialSavings = 0;
      for (var strategy in strategiesData) {
        totalPotentialSavings +=
            (strategy['potential_savings'] as num).toDouble();
      }

      // Get harvested losses
      final harvestingData = await client
          .from('tax_harvesting')
          .select('potential_tax_benefit')
          .eq('user_id', userId)
          .eq('executed', true);

      double harvestedBenefits = 0;
      for (var harvest in harvestingData) {
        harvestedBenefits +=
            (harvest['potential_tax_benefit'] as num).toDouble();
      }

      // Get opportunity count
      final opportunitiesCount = await client
          .from('tax_harvesting')
          .select()
          .eq('user_id', userId)
          .eq('executed', false)
          .count();

      // Get strategy count by status
      final strategiesCount = await client
          .from('tax_strategies')
          .select()
          .eq('user_id', userId)
          .count();

      return {
        'total_potential_savings': totalPotentialSavings,
        'harvested_benefits': harvestedBenefits,
        'opportunities_count': opportunitiesCount.count ?? 0,
        'strategies_count': strategiesCount.count ?? 0,
      };
    } catch (error) {
      throw Exception('Failed to fetch tax summary: $error');
    }
  }

  // Create new tax strategy
  Future<Map<String, dynamic>> createTaxStrategy({
    required String strategyName,
    required String strategyType,
    required double potentialSavings,
    String? notes,
  }) async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('tax_strategies')
          .insert({
            'user_id': userId,
            'strategy_name': strategyName,
            'strategy_type': strategyType,
            'potential_savings': potentialSavings,
            'notes': notes,
          })
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to create tax strategy: $error');
    }
  }

  // Execute tax harvesting
  Future<Map<String, dynamic>> executeTaxHarvesting(String harvestingId) async {
    try {
      final response = await client
          .from('tax_harvesting')
          .update({
            'executed': true,
            'execution_date': DateTime.now().toIso8601String().split('T')[0],
          })
          .eq('id', harvestingId)
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to execute tax harvesting: $error');
    }
  }

  // Upload tax document
  Future<Map<String, dynamic>> uploadTaxDocument({
    required String documentType,
    required String documentName,
    required int taxYear,
    String? fileUrl,
    String? category,
  }) async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('tax_documents')
          .insert({
            'user_id': userId,
            'document_type': documentType,
            'document_name': documentName,
            'tax_year': taxYear,
            'file_url': fileUrl,
            'category': category,
            'upload_date': DateTime.now().toIso8601String().split('T')[0],
          })
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to upload tax document: $error');
    }
  }

  // Get investment transactions for tax reporting
  Future<List<dynamic>> getInvestmentTransactions({
    String? portfolioId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query = client
          .from('investment_transactions')
          .select('*, esg_portfolios!inner(user_id)');

      final userId = await _getCurrentUserId();

      query = query.eq('esg_portfolios.user_id', userId);

      if (portfolioId != null) {
        query = query.eq('portfolio_id', portfolioId);
      }

      if (startDate != null) {
        query = query.gte(
            'transaction_date', startDate.toIso8601String().split('T')[0]);
      }

      if (endDate != null) {
        query = query.lte(
            'transaction_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await query.order('transaction_date', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch transactions: $error');
    }
  }

  // Calculate tax efficiency score
  Future<double> calculateTaxEfficiencyScore() async {
    try {
      final userId = await _getCurrentUserId();

      // Get completed strategies
      final completedStrategies = await client
          .from('tax_strategies')
          .select()
          .eq('user_id', userId)
          .eq('status', 'completed')
          .count();

      // Get executed harvesting
      final executedHarvesting = await client
          .from('tax_harvesting')
          .select()
          .eq('user_id', userId)
          .eq('executed', true)
          .count();

      // Simple scoring: each completed strategy = 10 points, each harvesting = 5 points
      final score = ((completedStrategies.count ?? 0) * 10) +
          ((executedHarvesting.count ?? 0) * 5);

      // Cap at 100
      return score > 100 ? 100.0 : score.toDouble();
    } catch (error) {
      throw Exception('Failed to calculate tax efficiency: $error');
    }
  }
}
