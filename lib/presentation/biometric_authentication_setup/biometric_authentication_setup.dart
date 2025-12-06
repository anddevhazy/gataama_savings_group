import 'package:flutter/material.dart';

import '../../services/biometric_auth_service.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/biometric_method_card.dart';
import './widgets/recent_activity_widget.dart';
import './widgets/security_score_widget.dart';

class BiometricAuthenticationSetup extends StatefulWidget {
  const BiometricAuthenticationSetup({Key? key}) : super(key: key);

  @override
  State<BiometricAuthenticationSetup> createState() =>
      _BiometricAuthenticationSetupState();
}

class _BiometricAuthenticationSetupState
    extends State<BiometricAuthenticationSetup> with TickerProviderStateMixin {
  final BiometricAuthService _authService = BiometricAuthService();
  List<dynamic> _biometricSettings = [];
  List<dynamic> _auditLog = [];
  bool _isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      final settings = await _authService.getBiometricSettings();
      final audit = await _authService.getSecurityAuditLog(limit: 10);
      setState(() {
        _biometricSettings = settings;
        _auditLog = audit;
        _isLoading = false;
      });
    } catch (error) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $error')),
      );
    }
  }

  void _showAddMethodDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Biometric Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.fingerprint, color: Colors.blue),
              title: Text('Fingerprint (Coming Soon)'),
              subtitle: Text('Device hardware required'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          'Fingerprint authentication requires compatible hardware')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.face, color: Colors.green),
              title: Text('Face ID (Coming Soon)'),
              subtitle: Text('Device hardware required'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content:
                          Text('Face ID requires compatible device hardware')),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.pin, color: Colors.orange),
              title: Text('Device PIN'),
              subtitle: Text('Available now'),
              onTap: () => _addDevicePinMethod(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addDevicePinMethod() async {
    Navigator.pop(context);
    try {
      await _authService.addBiometricMethod(
        methodType: 'device_pin',
        deviceId: 'DEVICE_${DateTime.now().millisecondsSinceEpoch}',
      );
      await _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Device PIN method added successfully')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add method: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Biometric Security',
        variant: CustomAppBarVariant.withBackButton,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildSecurityHeader(),
                TabBar(
                  controller: _tabController,
                  labelColor: Colors.blue,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: 'Methods'),
                    Tab(text: 'Activity'),
                    Tab(text: 'Settings'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMethodsTab(),
                      _buildActivityTab(),
                      _buildSettingsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSecurityHeader() {
    final activeCount =
        _biometricSettings.where((s) => s['status'] == 'active').length;
    final securityScore = activeCount > 0 ? 75 + (activeCount * 10) : 50;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          SecurityScoreWidget(
            score: securityScore.toDouble(),
            activeMethods: activeCount,
          ),
          SizedBox(height: 16),
          Text(
            'Your account is protected by $activeCount active security method${activeCount != 1 ? 's' : ''}',
            style: TextStyle(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMethodsTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        ..._biometricSettings.map((setting) => BiometricMethodCard(
              setting: setting,
              onToggle: (enabled) =>
                  _toggleMethod(setting['id'].toString(), enabled),
              onSetPrimary: () => _setPrimary(setting['id'].toString()),
              onAdjustSensitivity: (value) =>
                  _adjustSensitivity(setting['id'].toString(), value),
            )),
        SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _showAddMethodDialog,
          icon: Icon(Icons.add_circle_outline),
          label: Text('Add Authentication Method'),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildActivityTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Text(
          'Recent Security Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        ..._auditLog.map((log) => RecentActivityWidget(activity: log)),
      ],
    );
  }

  Widget _buildSettingsTab() {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: Text('Auto-lock on Exit'),
                subtitle: Text('Lock app when switching away'),
                value: true,
                onChanged: (value) {},
              ),
              Divider(height: 1),
              SwitchListTile(
                title: Text('Biometric Login'),
                subtitle: Text('Use biometrics for quick login'),
                value: true,
                onChanged: (value) {},
              ),
              Divider(height: 1),
              ListTile(
                title: Text('Security Notifications'),
                subtitle: Text('Alert me of suspicious activity'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {},
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: Icon(Icons.help_outline, color: Colors.blue),
            title: Text('Security Best Practices'),
            subtitle: Text('Learn how to stay secure'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Security Tips'),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('• Enable multiple authentication methods\n'),
                        Text('• Regularly review security activity\n'),
                        Text('• Use strong, unique passwords\n'),
                        Text('• Keep your device software updated\n'),
                        Text('• Never share authentication codes\n'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Got it'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _toggleMethod(String id, bool enabled) async {
    try {
      await _authService.toggleBiometricMethod(id, enabled);
      await _loadData();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to toggle method: $error')),
      );
    }
  }

  Future<void> _setPrimary(String id) async {
    try {
      await _authService.setPrimaryMethod(id);
      await _loadData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Primary method updated')),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to set primary: $error')),
      );
    }
  }

  Future<void> _adjustSensitivity(String id, double value) async {
    try {
      await _authService.updateSensitivity(id, value);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to adjust sensitivity: $error')),
      );
    }
  }
}