import './supabase_service.dart';
import 'dart:math'; // Add this import

class LoanCalculatorService {
  static final LoanCalculatorService _instance =
      LoanCalculatorService._internal();
  factory LoanCalculatorService() => _instance;
  LoanCalculatorService._internal();

  final _client = SupabaseService.instance.client;

  // Calculate loan payment
  Future<Map<String, dynamic>> calculateLoan({
    required double principalAmount,
    required double interestRate,
    required int termMonths,
    double processingFee = 0,
    double insuranceCost = 0,
  }) async {
    try {
      final monthlyRate = interestRate / 100 / 12;
      final monthlyPayment =
          monthlyRate == 0
              ? principalAmount / termMonths
              : principalAmount *
                  (monthlyRate * pow(1 + monthlyRate, termMonths)) /
                  (pow(1 + monthlyRate, termMonths) - 1);

      final totalPayment = monthlyPayment * termMonths;
      final totalInterest = totalPayment - principalAmount;
      final totalCost = totalPayment + processingFee + insuranceCost;

      return {
        'monthly_payment': monthlyPayment.toStringAsFixed(2),
        'total_interest': totalInterest.toStringAsFixed(2),
        'total_cost': totalCost.toStringAsFixed(2),
        'total_payment': totalPayment.toStringAsFixed(2),
      };
    } catch (error) {
      throw Exception('Loan calculation failed: $error');
    }
  }

  // Save loan calculation
  Future<Map<String, dynamic>> saveLoanCalculation({
    required String calculationName,
    required double principalAmount,
    required double interestRate,
    required int termMonths,
    String paymentFrequency = 'monthly',
    double processingFee = 0,
    double insuranceCost = 0,
    String? lenderName,
    String? lenderType,
    String? notes,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final calculations = await calculateLoan(
        principalAmount: principalAmount,
        interestRate: interestRate,
        termMonths: termMonths,
        processingFee: processingFee,
        insuranceCost: insuranceCost,
      );

      final response =
          await _client
              .from('loan_calculations')
              .insert({
                'user_id': userId,
                'calculation_name': calculationName,
                'principal_amount': principalAmount,
                'interest_rate': interestRate,
                'term_months': termMonths,
                'payment_frequency': paymentFrequency,
                'processing_fee': processingFee,
                'insurance_cost': insuranceCost,
                'monthly_payment': double.parse(
                  calculations['monthly_payment'],
                ),
                'total_interest': double.parse(calculations['total_interest']),
                'total_cost': double.parse(calculations['total_cost']),
                'lender_name': lenderName,
                'lender_type': lenderType,
                'notes': notes,
                'is_saved': true,
              })
              .select()
              .single();

      // Generate amortization schedule
      await _client.rpc(
        'generate_amortization_schedule',
        params: {'loan_calculation_id_param': response['id']},
      );

      return response;
    } catch (error) {
      throw Exception('Save loan calculation failed: $error');
    }
  }

  // Get saved calculations
  Future<List<Map<String, dynamic>>> getSavedCalculations() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _client
          .from('loan_calculations')
          .select()
          .eq('user_id', userId)
          .eq('is_saved', true)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Fetch saved calculations failed: $error');
    }
  }

  // Get amortization schedule
  Future<List<Map<String, dynamic>>> getAmortizationSchedule(
    String calculationId,
  ) async {
    try {
      final response = await _client
          .from('loan_amortization_schedule')
          .select()
          .eq('loan_calculation_id', calculationId)
          .order('payment_number', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Fetch amortization schedule failed: $error');
    }
  }

  // Get lenders for comparison
  Future<List<Map<String, dynamic>>> getLenders({String? lenderType}) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query = _client
          .from('loan_lenders')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true);

      if (lenderType != null) {
        query = query.eq('lender_type', lenderType);
      }

      final response = await query.order('lender_name', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (error) {
      throw Exception('Fetch lenders failed: $error');
    }
  }

  // Compare multiple lenders
  Future<List<Map<String, dynamic>>> compareLenders({
    required double amount,
    required int termMonths,
    List<String>? lenderIds,
  }) async {
    try {
      final lenders =
          lenderIds != null
              ? await Future.wait(
                lenderIds.map(
                  (id) =>
                      _client
                          .from('loan_lenders')
                          .select()
                          .eq('id', id)
                          .single(),
                ),
              )
              : await getLenders();

      final comparisons = <Map<String, dynamic>>[];

      for (final lender in lenders) {
        final rate =
            (lender['interest_rate_min'] + lender['interest_rate_max']) / 2;
        final calculation = await calculateLoan(
          principalAmount: amount,
          interestRate: rate,
          termMonths: termMonths,
          processingFee:
              amount * (lender['processing_fee_percentage'] ?? 0) / 100,
        );

        comparisons.add({
          'lender_id': lender['id'],
          'lender_name': lender['lender_name'],
          'lender_type': lender['lender_type'],
          'interest_rate': rate,
          'monthly_payment': calculation['monthly_payment'],
          'total_cost': calculation['total_cost'],
          'processing_fee': (amount *
                  (lender['processing_fee_percentage'] ?? 0) /
                  100)
              .toStringAsFixed(2),
        });
      }

      comparisons.sort(
        (a, b) => double.parse(
          a['total_cost'],
        ).compareTo(double.parse(b['total_cost'])),
      );

      return comparisons;
    } catch (error) {
      throw Exception('Lender comparison failed: $error');
    }
  }

  // Delete calculation
  Future<void> deleteCalculation(String calculationId) async {
    try {
      await _client.from('loan_calculations').delete().eq('id', calculationId);
    } catch (error) {
      throw Exception('Delete calculation failed: $error');
    }
  }
}