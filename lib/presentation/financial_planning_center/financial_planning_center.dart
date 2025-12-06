import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/financial_planning_service.dart';
import '../../services/supabase_service.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/budget_category_card.dart';
import './widgets/goal_card_widget.dart';
import './widgets/insurance_policy_card.dart';
import './widgets/retirement_calculator_widget.dart';

class FinancialPlanningCenter extends StatefulWidget {
  const FinancialPlanningCenter({super.key});

  @override
  State<FinancialPlanningCenter> createState() =>
      _FinancialPlanningCenterState();
}

class _FinancialPlanningCenterState extends State<FinancialPlanningCenter> {
  final FinancialPlanningService _service = FinancialPlanningService();
  bool _isLoading = false;
  String _selectedSection = 'goals';

  List<dynamic> _goals = [];
  List<dynamic> _retirementPlans = [];
  List<dynamic> _budgetCategories = [];
  List<dynamic> _insurancePolicies = [];
  Map<String, dynamic> _financialSummary = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userId = SupabaseService.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final userIdInt = int.tryParse(userId) ?? 0;

        final results = await Future.wait([
          _service.getFinancialGoals(userIdInt),
          _service.getRetirementPlans(userIdInt),
          _service.getBudgetCategories(userIdInt),
          _service.getInsurancePolicies(userIdInt),
          _service.getFinancialSummary(userIdInt),
        ]);

        setState(() {
          _goals = results[0] as List<dynamic>;
          _retirementPlans = results[1] as List<dynamic>;
          _budgetCategories = results[2] as List<dynamic>;
          _insurancePolicies = results[3] as List<dynamic>;
          _financialSummary = results[4] as Map<String, dynamic>;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load data: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(
        title: 'Financial Planning Center',
        centerTitle: true,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFinancialSummaryCard(),
                    const SizedBox(height: 24),
                    _buildSectionSelector(),
                    const SizedBox(height: 20),
                    _buildSelectedSection(),
                  ],
                ),
              ),
    );
  }

  Widget _buildFinancialSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B365D), Color(0xFF00A19A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Financial Overview',
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Goal Progress',
                  '${_financialSummary['goal_completion_rate'] ?? '0'}%',
                  Icons.track_changes,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryItem(
                  'Budget Used',
                  '${_financialSummary['budget_utilization_rate'] ?? '0'}%',
                  Icons.account_balance_wallet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: Colors.white.withAlpha(230),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionSelector() {
    final sections = [
      {'id': 'goals', 'label': 'Goal Planning', 'icon': Icons.flag},
      {'id': 'retirement', 'label': 'Retirement', 'icon': Icons.beach_access},
      {'id': 'budget', 'label': 'Budget', 'icon': Icons.pie_chart},
      {'id': 'insurance', 'label': 'Insurance', 'icon': Icons.security},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children:
            sections.map((section) {
              final isSelected = _selectedSection == section['id'];
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap:
                      () => setState(
                        () => _selectedSection = section['id'] as String,
                      ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected ? const Color(0xFF00A19A) : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color:
                            isSelected
                                ? const Color(0xFF00A19A)
                                : const Color(0xFFE0E0E0),
                        width: 1.5,
                      ),
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: const Color(0xFF00A19A).withAlpha(77),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                              : [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          section['icon'] as IconData,
                          size: 18,
                          color:
                              isSelected
                                  ? Colors.white
                                  : const Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          section['label'] as String,
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color:
                                isSelected
                                    ? Colors.white
                                    : const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildSelectedSection() {
    switch (_selectedSection) {
      case 'goals':
        return _buildGoalsSection();
      case 'retirement':
        return _buildRetirementSection();
      case 'budget':
        return _buildBudgetSection();
      case 'insurance':
        return _buildInsuranceSection();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildGoalsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Financial Goals',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1B365D),
              ),
            ),
            IconButton(
              onPressed: () => _showAddGoalDialog(),
              icon: const Icon(Icons.add_circle, color: Color(0xFF00A19A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _goals.isEmpty
            ? _buildEmptyState(
              'No goals yet. Create your first financial goal!',
            )
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _goals.length,
              itemBuilder:
                  (context, index) => GoalCardWidget(
                    goal: _goals[index],
                    onTap: () => _showGoalDetails(_goals[index]),
                  ),
            ),
      ],
    );
  }

  Widget _buildRetirementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Retirement Calculator',
          style: GoogleFonts.poppins(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B365D),
          ),
        ),
        const SizedBox(height: 12),
        _retirementPlans.isEmpty
            ? _buildEmptyState('Create your retirement plan to see projections')
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _retirementPlans.length,
              itemBuilder:
                  (context, index) => RetirementCalculatorWidget(
                    plan: _retirementPlans[index],
                    onUpdate: _loadData,
                  ),
            ),
      ],
    );
  }

  Widget _buildBudgetSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Budget Analyzer',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1B365D),
              ),
            ),
            IconButton(
              onPressed: () => _showAddBudgetDialog(),
              icon: const Icon(Icons.add_circle, color: Color(0xFF00A19A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _budgetCategories.isEmpty
            ? _buildEmptyState(
              'No budget categories. Start tracking your expenses!',
            )
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _budgetCategories.length,
              itemBuilder:
                  (context, index) => BudgetCategoryCard(
                    category: _budgetCategories[index],
                    onTap: () => _showBudgetDetails(_budgetCategories[index]),
                  ),
            ),
      ],
    );
  }

  Widget _buildInsuranceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Insurance Tracker',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1B365D),
              ),
            ),
            IconButton(
              onPressed: () => _showAddInsuranceDialog(),
              icon: const Icon(Icons.add_circle, color: Color(0xFF00A19A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _insurancePolicies.isEmpty
            ? _buildEmptyState('No insurance policies tracked')
            : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _insurancePolicies.length,
              itemBuilder:
                  (context, index) => InsurancePolicyCard(
                    policy: _insurancePolicies[index],
                    onTap:
                        () => _showInsuranceDetails(_insurancePolicies[index]),
                  ),
            ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        children: [
          Icon(Icons.info_outline, size: 48, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog() {
    // Implement add goal dialog
  }

  void _showGoalDetails(dynamic goal) {
    // Implement goal details screen
  }

  void _showAddBudgetDialog() {
    // Implement add budget dialog
  }

  void _showBudgetDetails(dynamic category) {
    // Implement budget details screen
  }

  void _showAddInsuranceDialog() {
    // Implement add insurance dialog
  }

  void _showInsuranceDetails(dynamic policy) {
    // Implement insurance details screen
  }
}