import './supabase_service.dart';
import 'dart:math'; // Add this import for pow function

class FinancialPlanningService {
  final dynamic _client = SupabaseService.instance.client; // Change type to dynamic

  // Financial Goals Operations
  Future<List<dynamic>> getFinancialGoals(int userId) async {
    try {
      final response = await _client
          .from('financial_goals')
          .select()
          .eq('user_id', userId)
          .order('priority', ascending: false)
          .order('target_date', ascending: true);
      return response;
    } catch (error) {
      throw Exception('Failed to fetch financial goals: $error');
    }
  }

  Future<void> createFinancialGoal(Map<String, dynamic> goalData) async {
    try {
      await _client.from('financial_goals').insert(goalData);
    } catch (error) {
      throw Exception('Failed to create financial goal: $error');
    }
  }

  Future<void> updateFinancialGoal(
    int goalId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('financial_goals').update(updates).eq('id', goalId);
    } catch (error) {
      throw Exception('Failed to update financial goal: $error');
    }
  }

  Future<void> deleteFinancialGoal(int goalId) async {
    try {
      await _client.from('financial_goals').delete().eq('id', goalId);
    } catch (error) {
      throw Exception('Failed to delete financial goal: $error');
    }
  }

  // Retirement Plans Operations
  Future<List<dynamic>> getRetirementPlans(int userId) async {
    try {
      final response = await _client
          .from('retirement_plans')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return response;
    } catch (error) {
      throw Exception('Failed to fetch retirement plans: $error');
    }
  }

  Future<void> createRetirementPlan(Map<String, dynamic> planData) async {
    try {
      await _client.from('retirement_plans').insert(planData);
    } catch (error) {
      throw Exception('Failed to create retirement plan: $error');
    }
  }

  Future<void> updateRetirementPlan(
    int planId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('retirement_plans').update(updates).eq('id', planId);
    } catch (error) {
      throw Exception('Failed to update retirement plan: $error');
    }
  }

  // Budget Operations
  Future<List<dynamic>> getBudgetCategories(int userId) async {
    try {
      final response = await _client
          .from('budget_categories')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return response;
    } catch (error) {
      throw Exception('Failed to fetch budget categories: $error');
    }
  }

  Future<List<dynamic>> getBudgetItems(int categoryId) async {
    try {
      final response = await _client
          .from('budget_items')
          .select()
          .eq('category_id', categoryId)
          .order('transaction_date', ascending: false);
      return response;
    } catch (error) {
      throw Exception('Failed to fetch budget items: $error');
    }
  }

  Future<void> createBudgetCategory(Map<String, dynamic> categoryData) async {
    try {
      await _client.from('budget_categories').insert(categoryData);
    } catch (error) {
      throw Exception('Failed to create budget category: $error');
    }
  }

  Future<void> createBudgetItem(Map<String, dynamic> itemData) async {
    try {
      await _client.from('budget_items').insert(itemData);
    } catch (error) {
      throw Exception('Failed to create budget item: $error');
    }
  }

  // Insurance Operations
  Future<List<dynamic>> getInsurancePolicies(int userId) async {
    try {
      final response = await _client
          .from('insurance_policies')
          .select()
          .eq('user_id', userId)
          .order('end_date', ascending: true);
      return response;
    } catch (error) {
      throw Exception('Failed to fetch insurance policies: $error');
    }
  }

  Future<void> createInsurancePolicy(Map<String, dynamic> policyData) async {
    try {
      await _client.from('insurance_policies').insert(policyData);
    } catch (error) {
      throw Exception('Failed to create insurance policy: $error');
    }
  }

  Future<void> updateInsurancePolicy(
    int policyId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client
          .from('insurance_policies')
          .update(updates)
          .eq('id', policyId);
    } catch (error) {
      throw Exception('Failed to update insurance policy: $error');
    }
  }

  Future<void> deleteInsurancePolicy(int policyId) async {
    try {
      await _client.from('insurance_policies').delete().eq('id', policyId);
    } catch (error) {
      throw Exception('Failed to delete insurance policy: $error');
    }
  }

  // Analytics and Calculations
  Future<Map<String, dynamic>> getFinancialSummary(int userId) async {
    try {
      final goalsData = await _client
          .from('financial_goals')
          .select('target_amount, current_amount')
          .eq('user_id', userId);

      final budgetData = await _client
          .from('budget_categories')
          .select('allocated_amount, spent_amount')
          .eq('user_id', userId);

      double totalGoalTarget = 0;
      double totalGoalProgress = 0;
      for (var goal in goalsData) {
        totalGoalTarget += (goal['target_amount'] ?? 0).toDouble();
        totalGoalProgress += (goal['current_amount'] ?? 0).toDouble();
      }

      double totalBudgetAllocated = 0;
      double totalBudgetSpent = 0;
      for (var budget in budgetData) {
        totalBudgetAllocated += (budget['allocated_amount'] ?? 0).toDouble();
        totalBudgetSpent += (budget['spent_amount'] ?? 0).toDouble();
      }

      return {
        'total_goal_target': totalGoalTarget,
        'total_goal_progress': totalGoalProgress,
        'goal_completion_rate':
            totalGoalTarget > 0
                ? (totalGoalProgress / totalGoalTarget * 100).toStringAsFixed(1)
                : '0.0',
        'total_budget_allocated': totalBudgetAllocated,
        'total_budget_spent': totalBudgetSpent,
        'budget_utilization_rate':
            totalBudgetAllocated > 0
                ? (totalBudgetSpent / totalBudgetAllocated * 100)
                    .toStringAsFixed(1)
                : '0.0',
      };
    } catch (error) {
      throw Exception('Failed to calculate financial summary: $error');
    }
  }

  double calculateRetirementProjection({
    required int currentAge,
    required int retirementAge,
    required double currentSavings,
    required double monthlyContribution,
    required double expectedReturnRate,
    double inflationRate = 3.0,
  }) {
    final years = retirementAge - currentAge;
    final months = years * 12;
    final monthlyRate = expectedReturnRate / 12 / 100;

    // Future value of current savings
    final fvCurrentSavings = currentSavings * pow(1 + monthlyRate, months);

    // Future value of monthly contributions (annuity)
    final fvContributions =
        monthlyContribution *
        ((pow(1 + monthlyRate, months) - 1) / monthlyRate);

    return fvCurrentSavings + fvContributions;
  }
}