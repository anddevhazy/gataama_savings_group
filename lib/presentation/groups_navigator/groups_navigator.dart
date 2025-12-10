import 'package:flutter/material.dart';

import '../../services/groups_service.dart';

/// Smart navigation widget that routes to groups based on availability
/// - If user has groups: navigates to first group details
/// - If no groups: shows empty state with create/join options
class GroupsNavigator extends StatefulWidget {
  const GroupsNavigator({super.key});

  @override
  State<GroupsNavigator> createState() => _GroupsNavigatorState();
}

class _GroupsNavigatorState extends State<GroupsNavigator> {
  final _groupsService = GroupsService();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _navigateToGroups();
  }

  Future<void> _navigateToGroups() async {
    try {
      setState(() => _isLoading = true);

      // Fetch user's groups
      final groups = await _groupsService.getUserGroups();

      if (!mounted) return;

      if (groups.isEmpty) {
        // No groups - show empty state
        setState(() => _isLoading = false);
      } else {
        // Navigate to first group's details
        Navigator.pushReplacementNamed(
          context,
          '/group-details',
          arguments: groups.first.id,
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Groups'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Groups'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Error Loading Groups',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/dashboard-home');
                  },
                  icon: const Icon(Icons.dashboard),
                  label: const Text('Go to Dashboard'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Empty state - no groups
    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.groups_outlined,
                size: 80,
                color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
              ),
              const SizedBox(height: 24),
              Text(
                'No Groups Yet',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Create or join a group to start saving together',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/create-group');
                },
                icon: const Icon(Icons.add),
                label: const Text('Create Group'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/dashboard-home');
                },
                icon: const Icon(Icons.dashboard),
                label: const Text('Go to Dashboard'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
