import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../services/account_management_service.dart';

class ApiManagementTab extends StatefulWidget {
  const ApiManagementTab({Key? key}) : super(key: key);

  @override
  State<ApiManagementTab> createState() => _ApiManagementTabState();
}

class _ApiManagementTabState extends State<ApiManagementTab> {
  final AccountManagementService _accountService = AccountManagementService();
  List<Map<String, dynamic>> _connections = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConnections();
  }

  Future<void> _loadConnections() async {
    try {
      final connections = await _accountService.getOAuthConnections();
      setState(() {
        _connections = connections;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to load connections: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _revokeConnection(String connectionId) async {
    try {
      await _accountService.revokeOAuthConsent(connectionId);
      await _loadConnections();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Connection revoked successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to revoke: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSecurityBanner(),
          SizedBox(height: 3.h),
          Text(
            'Connected Services',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          if (_connections.isEmpty)
            _buildEmptyState()
          else
            ..._connections
                .map((connection) => _buildConnectionCard(connection))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildSecurityBanner() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFF1565C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.security, color: Colors.white, size: 8.w),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Secure Connections',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'All connections use bank-level encryption',
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          SizedBox(height: 5.h),
          Icon(Icons.link_off, size: 20.w, color: Colors.grey),
          SizedBox(height: 2.h),
          Text(
            'No API Connections',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
          SizedBox(height: 1.h),
          Text(
            'Connect your accounts to enable data sync',
            style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 3.h),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_link),
            label: const Text('Connect Service'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E88E5),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionCard(Map<String, dynamic> connection) {
    final provider = connection['provider'] as String;
    final status = connection['consent_status'] as String;
    final grantedAt = connection['consent_granted_at'] != null
        ? DateTime.parse(connection['consent_granted_at'])
        : null;
    final expiresAt = connection['consent_expires_at'] != null
        ? DateTime.parse(connection['consent_expires_at'])
        : null;
    final scopes = (connection['scopes'] as List?)?.cast<String>() ?? [];

    IconData providerIcon;
    String providerName;

    switch (provider) {
      case 'plaid':
        providerIcon = Icons.account_balance;
        providerName = 'Plaid';
        break;
      case 'yodlee':
        providerIcon = Icons.cloud;
        providerName = 'Yodlee';
        break;
      default:
        providerIcon = Icons.api;
        providerName = provider.toUpperCase();
    }

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E88E5).withAlpha(26),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(providerIcon,
                      color: const Color(0xFF1E88E5), size: 7.w),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        providerName,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Open Banking API',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(status),
              ],
            ),
            SizedBox(height: 2.h),
            Divider(height: 1, color: Colors.grey[300]),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connected',
                        style: TextStyle(fontSize: 9.sp, color: Colors.grey),
                      ),
                      Text(
                        grantedAt != null
                            ? DateFormat('MMM dd, yyyy').format(grantedAt)
                            : 'N/A',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Expires',
                        style: TextStyle(fontSize: 9.sp, color: Colors.grey),
                      ),
                      Text(
                        expiresAt != null
                            ? DateFormat('MMM dd, yyyy').format(expiresAt)
                            : 'Never',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (scopes.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                'Permissions',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Wrap(
                spacing: 2.w,
                runSpacing: 1.h,
                children: scopes.map((scope) {
                  return Chip(
                    label: Text(
                      scope,
                      style: TextStyle(fontSize: 8.sp),
                    ),
                    backgroundColor: Colors.grey[200],
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
            ],
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Refresh'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF1E88E5),
                  ),
                ),
                SizedBox(width: 2.w),
                TextButton.icon(
                  onPressed: () => _showRevokeDialog(connection['id']),
                  icon: const Icon(Icons.link_off, size: 16),
                  label: const Text('Revoke'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFF44336),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case 'active':
        color = const Color(0xFF4CAF50);
        label = 'Active';
        icon = Icons.check_circle;
        break;
      case 'expired':
        color = const Color(0xFFFF9800);
        label = 'Expired';
        icon = Icons.warning;
        break;
      case 'revoked':
        color = const Color(0xFFF44336);
        label = 'Revoked';
        icon = Icons.block;
        break;
      default:
        color = Colors.grey;
        label = 'Pending';
        icon = Icons.pending;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 4.w, color: color),
          SizedBox(width: 1.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showRevokeDialog(String connectionId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Revoke Connection?'),
        content: const Text(
          'This will disconnect the service and stop data synchronization. Connected accounts will remain but will not update.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _revokeConnection(connectionId);
            },
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFF44336),
            ),
            child: const Text('Revoke'),
          ),
        ],
      ),
    );
  }
}
