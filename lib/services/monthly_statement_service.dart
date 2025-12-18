import './supabase_service.dart';

class MonthlyStatementService {
  static final MonthlyStatementService _instance =
      MonthlyStatementService._internal();
  factory MonthlyStatementService() => _instance;
  MonthlyStatementService._internal();

  final _client = SupabaseService.instance.client;

  // Generate monthly statement
  Future<Map<String, dynamic>> generateStatement({
    required DateTime periodStart,
    required DateTime periodEnd,
    String period = 'monthly',
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Get all transactions in period
      final transactions = await _client
          .from('transactions')
          .select()
          .eq('user_id', userId)
          .gte('transaction_date', periodStart.toIso8601String())
          .lte('transaction_date', periodEnd.toIso8601String());

      // Get group loan payments in period
      final loanPayments = await _client
          .from('loan_repayments')
          .select('*, group_loans!inner(borrower_id)')
          .gte('payment_date', periodStart.toIso8601String())
          .lte('payment_date', periodEnd.toIso8601String());

      // Calculate totals
      double totalIncome = 0;
      double totalExpenses = 0;
      double totalSavings = 0;
      double totalLoanPayments = 0;

      final Map<String, double> categoryBreakdown = {};
      final Map<String, double> incomeBreakdown = {};
      final List<Map<String, dynamic>> loanObligations = [];

      for (final transaction in transactions) {
        final amount = (transaction['amount'] as num).toDouble();
        final type = transaction['transaction_type'] as String;
        final category =
            transaction['description'] as String? ?? 'Uncategorized';

        if (type == 'contribution') {
          totalSavings += amount;
          categoryBreakdown['Savings'] =
              (categoryBreakdown['Savings'] ?? 0) + amount;
        } else if (type == 'payout') {
          totalIncome += amount;
          incomeBreakdown['Group Payout'] =
              (incomeBreakdown['Group Payout'] ?? 0) + amount;
        }
      }

      for (final payment in loanPayments) {
        final amount = (payment['amount'] as num).toDouble();
        totalLoanPayments += amount;

        loanObligations.add({
          'loan_id': payment['loan_id'],
          'amount': amount,
          'payment_date': payment['payment_date'],
          'principal': payment['principal_amount'],
          'interest': payment['interest_amount'],
        });
      }

      final netCashFlow = totalIncome - totalExpenses - totalLoanPayments;

      // Save statement
      final statement =
          await _client
              .from('monthly_statements')
              .insert({
                'user_id': userId,
                'statement_period': period,
                'period_start': periodStart.toIso8601String().split('T')[0],
                'period_end': periodEnd.toIso8601String().split('T')[0],
                'total_income': totalIncome,
                'total_expenses': totalExpenses,
                'total_savings': totalSavings,
                'total_loan_payments': totalLoanPayments,
                'net_cash_flow': netCashFlow,
                'transaction_categories': categoryBreakdown,
                'income_sources': incomeBreakdown,
                'expense_breakdown': {},
                'savings_breakdown': categoryBreakdown,
                'loan_obligations': loanObligations,
              })
              .select()
              .single();

      // Link transactions to statement
      for (final transaction in transactions) {
        await _client.from('statement_transactions').insert({
          'statement_id': statement['id'],
          'transaction_id': transaction['id'],
          'transaction_type': transaction['transaction_type'],
          'amount': transaction['amount'],
          'category': transaction['description'],
        });
      }

      return statement;
    } catch (error) {
      throw Exception('Generate statement failed: $error');
    }
  }

  // Get statements
  Future<List<Map<String, dynamic>>> getStatements({int limit = 12}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('monthly_statements')
          .select()
          .eq('user_id', userId)
          .order('period_start', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Fetch statements failed: $error');
    }
  }

  // Get statement details
  Future<Map<String, dynamic>> getStatementDetails(String statementId) async {
    try {
      final statement =
          await _client
              .from('monthly_statements')
              .select()
              .eq('id', statementId)
              .single();

      final transactions = await _client
          .from('statement_transactions')
          .select('*, transactions(*)')
          .eq('statement_id', statementId)
          .order('created_at', ascending: false);

      statement['transactions'] = transactions;
      return statement;
    } catch (error) {
      throw Exception('Fetch statement details failed: $error');
    }
  }

  // Get spending trends
  Future<Map<String, dynamic>> getSpendingTrends({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final statements = await _client
          .from('monthly_statements')
          .select()
          .eq('user_id', userId)
          .gte('period_start', startDate.toIso8601String().split('T')[0])
          .lte('period_end', endDate.toIso8601String().split('T')[0])
          .order('period_start', ascending: true);

      final monthlyData = <Map<String, dynamic>>[];
      double totalIncome = 0;
      double totalExpenses = 0;
      double totalSavings = 0;

      for (final statement in statements) {
        totalIncome += (statement['total_income'] as num).toDouble();
        totalExpenses += (statement['total_expenses'] as num).toDouble();
        totalSavings += (statement['total_savings'] as num).toDouble();

        monthlyData.add({
          'period': statement['period_start'],
          'income': statement['total_income'],
          'expenses': statement['total_expenses'],
          'savings': statement['total_savings'],
          'net_cash_flow': statement['net_cash_flow'],
        });
      }

      return {
        'monthly_data': monthlyData,
        'total_income': totalIncome,
        'total_expenses': totalExpenses,
        'total_savings': totalSavings,
        'average_income':
            statements.isNotEmpty ? totalIncome / statements.length : 0,
        'average_expenses':
            statements.isNotEmpty ? totalExpenses / statements.length : 0,
        'savings_rate':
            totalIncome > 0
                ? (totalSavings / totalIncome * 100).toStringAsFixed(2)
                : '0',
      };
    } catch (error) {
      throw Exception('Fetch spending trends failed: $error');
    }
  }

  // Delete statement
  Future<void> deleteStatement(String statementId) async {
    try {
      await _client.from('monthly_statements').delete().eq('id', statementId);
    } catch (error) {
      throw Exception('Delete statement failed: $error');
    }
  }
}
