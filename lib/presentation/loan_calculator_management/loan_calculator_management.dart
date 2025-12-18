import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/loan_calculator_service.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/active_loans_tab.dart';
import './widgets/amortization_schedule_tab.dart';
import './widgets/loan_calculator_tab.dart';
import './widgets/loan_comparison_tab.dart';

class LoanCalculatorManagement extends StatefulWidget {
  const LoanCalculatorManagement({Key? key}) : super(key: key);

  @override
  State<LoanCalculatorManagement> createState() =>
      _LoanCalculatorManagementState();
}

class _LoanCalculatorManagementState extends State<LoanCalculatorManagement>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loanService = LoanCalculatorService();

  bool _isLoading = false;
  List<Map<String, dynamic>> _savedCalculations = [];
  Map<String, dynamic>? _currentCalculation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadSavedCalculations();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedCalculations() async {
    setState(() => _isLoading = true);
    try {
      final calculations = await _loanService.getSavedCalculations();
      setState(() {
        _savedCalculations = calculations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading calculations: $e')),
        );
      }
    }
  }

  void _onCalculationChanged(Map<String, dynamic> calculation) {
    setState(() => _currentCalculation = calculation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Loan Calculator',
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          Container(
            color: Theme.of(context).primaryColor,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.inter(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
              tabs: const [
                Tab(text: 'Calculator'),
                Tab(text: 'Active Loans'),
                Tab(text: 'Compare'),
                Tab(text: 'Schedule'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                LoanCalculatorTab(
                  onCalculationChanged: _onCalculationChanged,
                  onRefresh: _loadSavedCalculations,
                ),
                ActiveLoansTab(
                  savedCalculations: _savedCalculations,
                  isLoading: _isLoading,
                  onRefresh: _loadSavedCalculations,
                ),
                LoanComparisonTab(currentCalculation: _currentCalculation),
                AmortizationScheduleTab(
                  currentCalculation: _currentCalculation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}