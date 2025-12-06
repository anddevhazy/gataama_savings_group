import 'package:flutter/material.dart';

class BiometricMethodCard extends StatelessWidget {
  final Map<String, dynamic> setting;
  final Function(bool) onToggle;
  final VoidCallback onSetPrimary;
  final Function(double) onAdjustSensitivity;

  const BiometricMethodCard({
    Key? key,
    required this.setting,
    required this.onToggle,
    required this.onSetPrimary,
    required this.onAdjustSensitivity,
  }) : super(key: key);

  IconData _getMethodIcon(String methodType) {
    switch (methodType) {
      case 'fingerprint':
        return Icons.fingerprint;
      case 'face_id':
        return Icons.face;
      case 'voice_recognition':
        return Icons.mic;
      case 'device_pin':
        return Icons.pin;
      case 'behavioral_pattern':
        return Icons.gesture;
      default:
        return Icons.security;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'pending_setup':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  String _getMethodLabel(String methodType) {
    switch (methodType) {
      case 'fingerprint':
        return 'Fingerprint';
      case 'face_id':
        return 'Face ID';
      case 'voice_recognition':
        return 'Voice Recognition';
      case 'device_pin':
        return 'Device PIN';
      case 'behavioral_pattern':
        return 'Behavioral Pattern';
      default:
        return 'Unknown Method';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = setting['status'] == 'active';
    final isPrimary = setting['is_primary_method'] ?? false;
    final successCount = setting['success_count'] ?? 0;
    final sensitivity = setting['sensitivity_level'] ?? 0.8;

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: _getStatusColor(setting['status']).withAlpha(51),
              child: Icon(
                _getMethodIcon(setting['method_type']),
                color: _getStatusColor(setting['status']),
              ),
            ),
            title: Row(
              children: [
                Text(_getMethodLabel(setting['method_type'])),
                if (isPrimary) ...[
                  SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Primary',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.blue.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Text(
              '${setting['status'].toString().replaceAll('_', ' ')} • Used $successCount times',
            ),
            trailing: Switch(
              value: isActive,
              onChanged: onToggle,
              activeColor: Colors.green,
            ),
          ),
          if (isActive) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sensitivity',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      Text(
                        '${(sensitivity * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: sensitivity,
                    min: 0.5,
                    max: 1.0,
                    divisions: 10,
                    label: '${(sensitivity * 100).toInt()}%',
                    onChanged: onAdjustSensitivity,
                  ),
                  SizedBox(height: 8),
                  if (!isPrimary)
                    TextButton.icon(
                      onPressed: onSetPrimary,
                      icon: Icon(Icons.star_outline, size: 18),
                      label: Text('Set as Primary'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.blue,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
