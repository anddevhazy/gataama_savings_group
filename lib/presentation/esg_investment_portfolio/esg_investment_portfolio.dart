import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/esg_investment_service.dart';
import './widgets/esg_scoring_tab.dart';
import './widgets/impact_metrics_tab.dart';
import './widgets/performance_analytics_tab.dart';
import './widgets/portfolio_overview_tab.dart';

class EsgInvestmentPortfolio extends StatefulWidget {
  const EsgInvestmentPortfolio({super.key});

  @override
  State<EsgInvestmentPortfolio> createState() => _EsgInvestmentPortfolioState();
}

class _EsgInvestmentPortfolioState extends State<EsgInvestmentPortfolio>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _esgService = EsgInvestmentService();

  bool _isLoading = true;
  List<dynamic> _portfolios = [];
  Map<String, dynamic>? _selectedPortfolio;
  List<dynamic> _investments = [];
  Map<String, dynamic>? _portfolioStats;
  List<dynamic> _esgNews = [];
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

      final portfolios = await _esgService.getUserPortfolios();

      if (portfolios.isNotEmpty) {
        final firstPortfolio = portfolios[0];
        final investments =
            await _esgService.getPortfolioInvestments(firstPortfolio['id']);
        final stats = await _esgService.getPortfolioStats(firstPortfolio['id']);

        setState(() {
          _portfolios = portfolios;
          _selectedPortfolio = firstPortfolio;
          _investments = investments;
          _portfolioStats = stats;
        });
      }

      final news = await _esgService.getEsgNews(limit: 10);

      setState(() {
        _esgNews = news;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _selectPortfolio(Map<String, dynamic> portfolio) async {
    try {
      setState(() => _isLoading = true);

      final investments =
          await _esgService.getPortfolioInvestments(portfolio['id']);
      final stats = await _esgService.getPortfolioStats(portfolio['id']);

      setState(() {
        _selectedPortfolio = portfolio;
        _investments = investments;
        _portfolioStats = stats;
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
          'ESG Investment Portfolio',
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
              // Navigate to create portfolio screen
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Portfolio'),
            Tab(text: 'ESG Score'),
            Tab(text: 'Impact'),
            Tab(text: 'Analytics'),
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
              : _portfolios.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.account_balance_wallet,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16.h),
                          Text(
                            'No portfolios yet',
                            style: GoogleFonts.inter(fontSize: 18.sp),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Create your first ESG portfolio',
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          ElevatedButton.icon(
                            onPressed: () {
                              // Navigate to create portfolio
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Create Portfolio'),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        // Portfolio selector
                        Container(
                          padding: EdgeInsets.all(16.w),
                          color: Theme.of(context).colorScheme.surface,
                          child: DropdownButton<Map<String, dynamic>>(
                            value: _selectedPortfolio,
                            isExpanded: true,
                            items: _portfolios.map((portfolio) {
                              return DropdownMenuItem<Map<String, dynamic>>(
                                value: portfolio,
                                child: Text(
                                  portfolio['portfolio_name'],
                                  style: GoogleFonts.inter(fontSize: 16.sp),
                                ),
                              );
                            }).toList(),
                            onChanged: (portfolio) {
                              if (portfolio != null) {
                                _selectPortfolio(portfolio);
                              }
                            },
                          ),
                        ),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              PortfolioOverviewTab(
                                portfolio: _selectedPortfolio!,
                                investments: _investments,
                                stats: _portfolioStats!,
                              ),
                              EsgScoringTab(
                                portfolio: _selectedPortfolio!,
                                investments: _investments,
                              ),
                              ImpactMetricsTab(
                                portfolio: _selectedPortfolio!,
                                investments: _investments,
                              ),
                              PerformanceAnalyticsTab(
                                portfolio: _selectedPortfolio!,
                                investments: _investments,
                                news: _esgNews,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
    );
  }
}
