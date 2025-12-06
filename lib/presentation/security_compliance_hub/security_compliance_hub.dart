import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/security_service.dart';
import './widgets/ai_assistant_section.dart';
import './widgets/auth_settings_section.dart';
import './widgets/blockchain_wallet_section.dart';
import './widgets/compliance_status_section.dart';
import './widgets/privacy_controls_section.dart';
import './widgets/regulatory_reports_section.dart';

class SecurityComplianceHub extends StatefulWidget {
  const SecurityComplianceHub({Key? key}) : super(key: key);

  @override
  State<SecurityComplianceHub> createState() => _SecurityComplianceHubState();
}

class _SecurityComplianceHubState extends State<SecurityComplianceHub> {
  final SecurityService _securityService = SecurityService();
  final AuthService _authService = AuthService.instance;

  bool _isLoading = true;
  String? _userId;
  List<Map<String, dynamic>> _authSettings = [];
  List<Map<String, dynamic>> _complianceData = [];
  List<Map<String, dynamic>> _wallets = [];
  List<Map<String, dynamic>> _reports = [];

  // Expandable section states
  bool _authExpanded = true;
  bool _complianceExpanded = false;
  bool _walletExpanded = false;
  bool _aiExpanded = false;
  bool _reportsExpanded = false;
  bool _privacyExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final user = _authService.currentUser;
      if (user == null) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, AppRoutes.signIn);
        }
        return;
      }

      _userId = user.id;

      // Load all security data
      final results = await Future.wait([
        _securityService.getUserAuthSettings(_userId!),
        _securityService.getUserCompliance(_userId!),
        _securityService.getBlockchainWallets(_userId!),
        _securityService.getRegulatoryReports(_userId!),
      ]);

      setState(() {
        _authSettings = results[0];
        _complianceData = results[1];
        _wallets = results[2];
        _reports = results[3];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading security data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Security & Compliance',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with security score
                    _buildSecurityScoreCard(),
                    SizedBox(height: 20.h),

                    // Authentication Settings Section
                    _buildExpandableSection(
                      title: 'Authentication Settings',
                      icon: Icons.fingerprint,
                      isExpanded: _authExpanded,
                      onToggle: () =>
                          setState(() => _authExpanded = !_authExpanded),
                      child: AuthSettingsSection(
                        userId: _userId!,
                        authSettings: _authSettings,
                        onRefresh: _loadData,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Compliance Status Section
                    _buildExpandableSection(
                      title: 'Compliance Status',
                      icon: Icons.verified_user,
                      isExpanded: _complianceExpanded,
                      onToggle: () => setState(
                          () => _complianceExpanded = !_complianceExpanded),
                      child: ComplianceStatusSection(
                        userId: _userId!,
                        complianceData: _complianceData,
                        onRefresh: _loadData,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Blockchain Wallet Section
                    _buildExpandableSection(
                      title: 'Blockchain Wallets',
                      icon: Icons.account_balance_wallet,
                      isExpanded: _walletExpanded,
                      onToggle: () =>
                          setState(() => _walletExpanded = !_walletExpanded),
                      child: BlockchainWalletSection(
                        userId: _userId!,
                        wallets: _wallets,
                        onRefresh: _loadData,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // AI Assistant Section
                    _buildExpandableSection(
                      title: 'AI Assistant',
                      icon: Icons.smart_toy,
                      isExpanded: _aiExpanded,
                      onToggle: () =>
                          setState(() => _aiExpanded = !_aiExpanded),
                      child: AiAssistantSection(userId: _userId!),
                    ),
                    SizedBox(height: 16.h),

                    // Regulatory Reports Section
                    _buildExpandableSection(
                      title: 'Regulatory Reports',
                      icon: Icons.description,
                      isExpanded: _reportsExpanded,
                      onToggle: () =>
                          setState(() => _reportsExpanded = !_reportsExpanded),
                      child: RegulatoryReportsSection(
                        userId: _userId!,
                        reports: _reports,
                        onRefresh: _loadData,
                      ),
                    ),
                    SizedBox(height: 16.h),

                    // Privacy Controls Section
                    _buildExpandableSection(
                      title: 'Privacy Controls',
                      icon: Icons.privacy_tip,
                      isExpanded: _privacyExpanded,
                      onToggle: () =>
                          setState(() => _privacyExpanded = !_privacyExpanded),
                      child: PrivacyControlsSection(
                        userId: _userId!,
                        onRefresh: _loadData,
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSecurityScoreCard() {
    final avgScore = _complianceData.isEmpty
        ? 0
        : (_complianceData
                    .map((c) => c['compliance_score'] as int? ?? 0)
                    .reduce((a, b) => a + b) /
                _complianceData.length)
            .round();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: avgScore >= 80
              ? [Colors.green.shade400, Colors.green.shade600]
              : avgScore >= 60
                  ? [Colors.orange.shade400, Colors.orange.shade600]
                  : [Colors.red.shade400, Colors.red.shade600],
        ),
        borderRadius: BorderRadius.circular(16.w),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.security,
              color: Colors.white,
              size: 32.w,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Security Score',
                  style: TextStyle(
                    color: Colors.white.withAlpha(230),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$avgScore / 100',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            avgScore >= 80
                ? Icons.check_circle
                : avgScore >= 60
                    ? Icons.warning
                    : Icons.error,
            color: Colors.white,
            size: 32.w,
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(12.w),
              bottom: isExpanded ? Radius.zero : Radius.circular(12.w),
            ),
            child: Container(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Icon(icon, color: Theme.of(context).primaryColor),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1, color: Colors.grey.shade200),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: child,
            ),
          ],
        ],
      ),
    );
  }
}