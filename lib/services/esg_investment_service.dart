import './supabase_service.dart';

class EsgInvestmentService {
  final client = SupabaseService.instance.client;

  // Helper method to get current user's profile ID
  Future<int> _getCurrentUserId() async {
    final authUserId = client.auth.currentUser?.id;
    if (authUserId == null) throw Exception('User not authenticated');

    // Get profile ID from profiles table using auth hash
    final response =
        await client.from('profiles').select('id').limit(1).single();

    return response['id'] as int;
  }

  // Fetch user's ESG portfolios
  Future<List<dynamic>> getUserPortfolios() async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('esg_portfolios')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch portfolios: $error');
    }
  }

  // Fetch investments for a specific portfolio
  Future<List<dynamic>> getPortfolioInvestments(String portfolioId) async {
    try {
      final response = await client
          .from('esg_investments')
          .select()
          .eq('portfolio_id', portfolioId)
          .order('allocation_percentage', ascending: false);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch investments: $error');
    }
  }

  // Fetch portfolio statistics
  Future<Map<String, dynamic>> getPortfolioStats(String portfolioId) async {
    try {
      // Get portfolio details
      final portfolio = await client
          .from('esg_portfolios')
          .select()
          .eq('id', portfolioId)
          .single();

      // Get investments count
      final investmentsData = await client
          .from('esg_investments')
          .select()
          .eq('portfolio_id', portfolioId)
          .count();

      // Calculate sector distribution
      final investments = await client
          .from('esg_investments')
          .select('sector, allocation_percentage')
          .eq('portfolio_id', portfolioId);

      final sectorDistribution = <String, double>{};
      for (var inv in investments) {
        final sector = inv['sector'] as String;
        final percentage = (inv['allocation_percentage'] as num).toDouble();
        sectorDistribution[sector] =
            (sectorDistribution[sector] ?? 0) + percentage;
      }

      return {
        'total_value': portfolio['total_value'],
        'esg_score': portfolio['esg_score'],
        'carbon_offset': portfolio['carbon_offset_kg'],
        'social_impact': portfolio['social_impact_score'],
        'governance_score': portfolio['governance_score'],
        'investments_count': investmentsData.count,
        'sector_distribution': sectorDistribution,
      };
    } catch (error) {
      throw Exception('Failed to fetch portfolio stats: $error');
    }
  }

  // Fetch ESG news
  Future<List<dynamic>> getEsgNews({int limit = 10}) async {
    try {
      final response = await client
          .from('esg_news')
          .select()
          .order('published_date', ascending: false)
          .limit(limit);

      return response;
    } catch (error) {
      throw Exception('Failed to fetch ESG news: $error');
    }
  }

  // Create new portfolio
  Future<Map<String, dynamic>> createPortfolio({
    required String portfolioName,
    required double totalValue,
    required double esgScore,
  }) async {
    try {
      final userId = await _getCurrentUserId();

      final response = await client
          .from('esg_portfolios')
          .insert({
            'user_id': userId,
            'portfolio_name': portfolioName,
            'total_value': totalValue,
            'esg_score': esgScore,
          })
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to create portfolio: $error');
    }
  }

  // Add investment to portfolio
  Future<Map<String, dynamic>> addInvestment({
    required String portfolioId,
    required String investmentName,
    required String sector,
    required String esgRating,
    required double allocationPercentage,
    required double currentValue,
    required DateTime purchaseDate,
  }) async {
    try {
      final response = await client
          .from('esg_investments')
          .insert({
            'portfolio_id': portfolioId,
            'investment_name': investmentName,
            'sector': sector,
            'esg_rating': esgRating,
            'allocation_percentage': allocationPercentage,
            'current_value': currentValue,
            'purchase_date': purchaseDate.toIso8601String(),
          })
          .select()
          .single();

      return response;
    } catch (error) {
      throw Exception('Failed to add investment: $error');
    }
  }

  // Get investment performance by sector
  Future<List<Map<String, dynamic>>> getSectorPerformance() async {
    try {
      final userId = await _getCurrentUserId();

      final portfolios = await client
          .from('esg_portfolios')
          .select('id')
          .eq('user_id', userId);

      if (portfolios.isEmpty) return [];

      final portfolioIds = portfolios.map((p) => p['id']).toList();

      final investments = await client
          .from('esg_investments')
          .select('sector, current_value, esg_rating')
          .inFilter('portfolio_id', portfolioIds);

      final sectorMap = <String, Map<String, dynamic>>{};

      for (var inv in investments) {
        final sector = inv['sector'] as String;
        final value = (inv['current_value'] as num).toDouble();

        if (!sectorMap.containsKey(sector)) {
          sectorMap[sector] = {'total_value': 0.0, 'count': 0};
        }

        sectorMap[sector]!['total_value'] =
            (sectorMap[sector]!['total_value'] as double) + value;
        sectorMap[sector]!['count'] = (sectorMap[sector]!['count'] as int) + 1;
      }

      return sectorMap.entries
          .map((e) => {
                'sector': e.key,
                'total_value': e.value['total_value'],
                'count': e.value['count'],
              })
          .toList();
    } catch (error) {
      throw Exception('Failed to fetch sector performance: $error');
    }
  }
}
