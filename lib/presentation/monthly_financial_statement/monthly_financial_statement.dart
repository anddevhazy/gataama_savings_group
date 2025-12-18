import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/monthly_statement_service.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/spending_trends_widget.dart';
import './widgets/statement_details_widget.dart';
import './widgets/statement_overview_widget.dart';

class MonthlyFinancialStatement extends StatefulWidget {
  const MonthlyFinancialStatement({super.key});

  @override
  State<MonthlyFinancialStatement> createState() =>
      _MonthlyFinancialStatementState();
}

class _MonthlyFinancialStatementState extends State<MonthlyFinancialStatement>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _statementService = MonthlyStatementService();

  bool _isLoading = false;
  List<Map<String, dynamic>> _statements = [];
  Map<String, dynamic>? _selectedStatement;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStatements();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatements() async {
    setState(() => _isLoading = true);
    try {
      final statements = await _statementService.getStatements();
      setState(() {
        _statements = statements;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading statements: $e')));
      }
    }
  }

  Future<void> _generateStatement() async {
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month, 1);
    final endDate = DateTime(now.year, now.month + 1, 0);

    setState(() => _isLoading = true);
    try {
      final statement = await _statementService.generateStatement(
        periodStart: startDate,
        periodEnd: endDate,
      );

      setState(() {
        _statements.insert(0, statement);
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Statement generated successfully')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Generation failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'Monthly Statement',
        centerTitle: true,
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _generateStatement,
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Generate New Statement',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Theme.of(context).primaryColor,
            child: TabBar(
              controller: _tabController,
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
                Tab(text: 'Overview'),
                Tab(text: 'Details'),
                Tab(text: 'Trends'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                StatementOverviewWidget(
                  statements: _statements,
                  isLoading: _isLoading,
                  onRefresh: _loadStatements,
                  onStatementSelected: (statement) {
                    setState(() => _selectedStatement = statement);
                    _tabController.animateTo(1);
                  },
                ),
                StatementDetailsWidget(statement: _selectedStatement),
                SpendingTrendsWidget(statements: _statements),
              ],
            ),
          ),
        ],
      ),
    );
  }
}