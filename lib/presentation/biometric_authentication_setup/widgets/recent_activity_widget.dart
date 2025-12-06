import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class RecentActivityWidget extends StatelessWidget {
  final Map<String, dynamic> activity;

  const RecentActivityWidget({Key? key, required this.activity})
      : super(key: key);

  IconData _getEventIcon(String eventType) {
    if (eventType.contains('Login')) return Icons.login;
    if (eventType.contains('Logout')) return Icons.logout;
    if (eventType.contains('Failed')) return Icons.error_outline;
    if (eventType.contains('Modified')) return Icons.settings;
    return Icons.info_outline;
  }

  Color _getEventColor(bool success) {
    return success ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final success = activity['success'] ?? true;
    final timestamp = activity['timestamp'] != null
        ? DateTime.parse(activity['timestamp'])
        : DateTime.now();
    final timeString = DateFormat('MMM dd, yyyy hh:mm a').format(timestamp);

    return Card(
      margin: EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getEventColor(success).withAlpha(51),
          child: Icon(
            _getEventIcon(activity['event_type']),
            color: _getEventColor(success),
            size: 20,
          ),
        ),
        title: Text(activity['event_type']),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(timeString),
            if (activity['biometric_method'] != null)
              Text(
                'Method: ${activity['biometric_method']}',
                style: TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getEventColor(success).withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            success ? 'Success' : 'Failed',
            style: TextStyle(
              color: _getEventColor(success),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
