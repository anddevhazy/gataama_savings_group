import './supabase_service.dart';

/// Service for AI-powered robo-advisory features
class AiRoboAdvisoryService {
  final _client = SupabaseService.instance.client;

  /// Get user's AI risk profile
  Future<Map<String, dynamic>?> getRiskProfile() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('ai_risk_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      return response;
    } catch (error) {
      throw Exception('Failed to fetch risk profile: $error');
    }
  }

  /// Create or update risk profile
  Future<void> updateRiskProfile({
    required String riskTolerance,
    required int investmentHorizon,
    required double monthlyIncome,
    required double monthlyExpenses,
    required double savingsGoal,
    required List<String> financialGoals,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final existing = await getRiskProfile();

      final data = {
        'user_id': userId,
        'risk_tolerance': riskTolerance,
        'investment_horizon_years': investmentHorizon,
        'monthly_income': monthlyIncome,
        'monthly_expenses': monthlyExpenses,
        'savings_goal': savingsGoal,
        'financial_goals': financialGoals,
        'debt_to_income_ratio':
            monthlyIncome > 0 ? (monthlyExpenses / monthlyIncome) * 100 : 0,
        'last_assessment_date': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (existing == null) {
        await _client.from('ai_risk_profiles').insert(data);
      } else {
        await _client
            .from('ai_risk_profiles')
            .update(data)
            .eq('user_id', userId);
      }
    } catch (error) {
      throw Exception('Failed to update risk profile: $error');
    }
  }

  /// Get AI investment recommendations
  Future<List<dynamic>> getInvestmentRecommendations(
      {bool activeOnly = true}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query = _client
          .from('ai_investment_recommendations')
          .select()
          .eq('user_id', userId);

      if (activeOnly) {
        query = query.eq('is_active', true);
      }

      final response =
          await query.order('priority', ascending: false).order('created_at');

      return response;
    } catch (error) {
      throw Exception('Failed to fetch recommendations: $error');
    }
  }

  /// Get portfolio rebalancing suggestions
  Future<List<dynamic>> getRebalancingSuggestions() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('portfolio_rebalancing')
          .select()
          .eq('user_id', userId)
          .eq('is_executed', false)
          .order('created_at', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch rebalancing suggestions: $error');
    }
  }

  /// Mark rebalancing as executed
  Future<void> executeRebalancing(String rebalancingId) async {
    try {
      await _client.from('portfolio_rebalancing').update({
        'is_executed': true,
        'executed_at': DateTime.now().toIso8601String(),
      }).eq('id', rebalancingId);
    } catch (error) {
      throw Exception('Failed to execute rebalancing: $error');
    }
  }

  /// Get market sentiment analysis
  Future<List<dynamic>> getMarketSentiment() async {
    try {
      final response = await _client
          .from('market_sentiment_analysis')
          .select()
          .gte('valid_until', DateTime.now().toIso8601String())
          .order('sector');

      return response;
    } catch (error) {
      throw Exception('Failed to fetch market sentiment: $error');
    }
  }

  /// Save voice command history
  Future<void> logVoiceCommand({
    required String commandText,
    required String commandType,
    required String responseText,
    required bool success,
    int? executionTimeMs,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('voice_command_history').insert({
        'user_id': userId,
        'command_text': commandText,
        'command_type': commandType,
        'response_text': responseText,
        'success': success,
        'execution_time_ms': executionTimeMs,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (error) {
      print('Failed to log voice command: $error');
    }
  }

  /// Get voice command history
  Future<List<dynamic>> getVoiceCommandHistory({int limit = 20}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('voice_command_history')
          .select()
          .eq('user_id', userId)
          .order('timestamp', ascending: false)
          .limit(limit);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch voice command history: $error');
    }
  }

  /// Calculate portfolio health score
  Future<Map<String, dynamic>> calculatePortfolioHealth() async {
    try {
      final riskProfile = await getRiskProfile();
      final recommendations = await getInvestmentRecommendations();

      if (riskProfile == null) {
        return {
          'score': 0.0,
          'status': 'No Risk Profile',
          'message':
              'Complete your risk assessment to get personalized insights'
        };
      }

      final activeRecommendations =
          recommendations.where((r) => r['is_active'] == true).length;
      final highPriorityCount = recommendations
          .where((r) => r['priority'] == 'high' || r['priority'] == 'critical')
          .length;

      double score = 70.0;
      if (activeRecommendations > 0) score += 10.0;
      if (highPriorityCount == 0) score += 10.0;
      if (riskProfile['last_assessment_date'] != null) {
        final lastAssessment =
            DateTime.parse(riskProfile['last_assessment_date']);
        final daysSince = DateTime.now().difference(lastAssessment).inDays;
        if (daysSince < 30) score += 10.0;
      }

      String status = 'Good';
      if (score >= 90)
        status = 'Excellent';
      else if (score >= 75)
        status = 'Good';
      else if (score >= 60)
        status = 'Fair';
      else
        status = 'Needs Attention';

      return {
        'score': score,
        'status': status,
        'message':
            'Your portfolio is $status. ${highPriorityCount > 0 ? "Review high-priority recommendations." : "Keep up the good work!"}',
        'active_recommendations': activeRecommendations,
        'high_priority_count': highPriorityCount,
      };
    } catch (error) {
      throw Exception('Failed to calculate portfolio health: $error');
    }
  }
}
