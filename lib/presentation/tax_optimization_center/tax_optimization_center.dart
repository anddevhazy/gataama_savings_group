import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/tax_optimization_service.dart';
import './widgets/tax_dashboard_widget.dart';
import './widgets/tax_documents_widget.dart';
import './widgets/tax_harvesting_widget.dart';
import './widgets/tax_strategies_widget.dart';

class TaxOptimizationCenter extends StatefulWidget {
  const TaxOptimizationCenter({super.key});

  @override
  State<TaxOptimizationCenter> createState() => _TaxOptimizationCenterState();
}

class _TaxOptimizationCenterState extends State<TaxOptimizationCenter>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _taxService = TaxOptimizationService();

  bool _isLoading = true;
  Map<String, dynamic>? _taxSummary;
  List<dynamic> _strategies = [];
  List<dynamic> _harvestingOpportunities = [];
  List<dynamic> _documents = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final summary = await _taxService.getTaxSavingsSummary();
      final strategies = await _taxService.getTaxStrategies();
      final harvesting = await _taxService.getTaxHarvestingOpportunities();
      final documents = await _taxService.getTaxDocuments();

      setState(() {
        _taxSummary = summary;
        _strategies = strategies;
        _harvestingOpportunities = harvesting;
        _documents = documents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Tax Optimization Center',
          style: GoogleFonts.inter(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate to create tax strategy screen
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Strategies'),
            Tab(text: 'Tax Harvesting'),
            Tab(text: 'Documents'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      SizedBox(height: 16.h),
                      Text(
                        'Error loading data',
                        style: GoogleFonts.inter(fontSize: 16.sp),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        _errorMessage!,
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    TaxDashboardWidget(
                      summary: _taxSummary!,
                      onRefresh: _loadData,
                    ),
                    TaxStrategiesWidget(
                      strategies: _strategies,
                      onRefresh: _loadData,
                    ),
                    TaxHarvestingWidget(
                      opportunities: _harvestingOpportunities,
                      onRefresh: _loadData,
                    ),
                    TaxDocumentsWidget(
                      documents: _documents,
                      onRefresh: _loadData,
                    ),
                  ],
                ),
    );
  }
}
