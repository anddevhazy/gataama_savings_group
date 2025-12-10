import 'package:gataama/models/group_message.dart';
import 'package:gataama/models/savings_group.dart';
import 'package:gataama/models/transaction.dart';
import 'package:gataama/services/supabase_service.dart';

class GroupsService {
  final _supabase = SupabaseService.instance.client;

  // Get user's groups
  Future<List<SavingsGroup>> getUserGroups() async {
    try {
      final response = await _supabase
          .from('savings_groups')
          .select('''
            *,
            group_members!inner(user_id, status)
          ''')
          .eq('group_members.user_id', _supabase.auth.currentUser!.id)
          .eq('group_members.status', 'active')
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => SavingsGroup.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch groups: $e');
    }
  }

  // Create a new group
  Future<String> createGroup({
    required String name,
    required String description,
    required String groupType,
    required double contributionAmount,
    required String currency,
    required String contributionFrequency,
    required String meetingFrequency,
    String? meetingDay,
    String? meetingTime,
    double? targetAmount,
    int memberLimit = 10,
  }) async {
    try {
      print('🔵 [GroupsService] Starting group creation...');
      print('📝 Group name: $name');
      print('💰 Contribution: $contributionAmount $currency');

      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) {
        print('❌ [GroupsService] ERROR: User not authenticated');
        throw Exception('User not authenticated');
      }
      print('✅ [GroupsService] Current user ID: $currentUserId');

      print('📤 [GroupsService] Inserting group into database...');
      print('📊 Data: ${{
        'name': name,
        'group_type': groupType.toLowerCase(),
        'contribution_amount': contributionAmount,
        'currency': currency,
      }}');

      // Create the group
      final groupResponse = await _supabase
          .from('savings_groups')
          .insert({
            'name': name,
            'description': description,
            'group_type': groupType.toLowerCase(),
            'status': 'active',
            'created_by': currentUserId,
            'contribution_amount': contributionAmount,
            'currency': currency,
            'contribution_frequency': contributionFrequency.toLowerCase(),
            'meeting_frequency': meetingFrequency.toLowerCase(),
            'meeting_day': meetingDay,
            'meeting_time': meetingTime,
            'target_amount': targetAmount,
            'total_members': 1, // Creator is first member
            'total_savings': 0,
            'start_date': DateTime.now().toIso8601String().split('T')[0],
          })
          .select()
          .single();

      print('✅ [GroupsService] Group created successfully!');
      final groupId = groupResponse['id'] as String;
      print('🆔 Group ID: $groupId');

      print('👥 [GroupsService] Adding creator as admin member...');
      // Add creator as admin member
      await _supabase.from('group_members').insert({
        'group_id': groupId,
        'user_id': currentUserId,
        'role': 'admin',
        'status': 'active',
        'total_contributions': 0,
        'pending_contributions': 0,
        'penalties': 0,
        'payouts_received': 0,
      });

      print('✅ [GroupsService] Admin member added successfully!');
      print('🎉 [GroupsService] Group creation complete! ID: $groupId');
      return groupId;
    } catch (e) {
      print('❌ [GroupsService] ERROR creating group: $e');
      print('🔍 Error type: ${e.runtimeType}');
      if (e.toString().contains('PostgrestException')) {
        print('💾 Database error details: $e');
      }
      throw Exception('Failed to create group: $e');
    }
  }

  // Get group messages with sender info
  Future<List<GroupMessage>> getGroupMessages(
    String groupId, {
    int limit = 50,
  }) async {
    try {
      final response = await _supabase
          .from('group_messages')
          .select('''
            *,
            user_profiles!sender_id(full_name, avatar_url)
          ''')
          .eq('group_id', groupId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List).map((json) {
        final senderData = json['user_profiles'] as Map<String, dynamic>?;
        return GroupMessage.fromJson({
          ...json,
          'sender_name': senderData?['full_name'],
          'sender_avatar': senderData?['avatar_url'],
        });
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  // Send message
  Future<GroupMessage> sendMessage({
    required String groupId,
    required String content,
    String messageType = 'text',
    String? replyToId,
  }) async {
    try {
      final response = await _supabase
          .from('group_messages')
          .insert({
            'group_id': groupId,
            'sender_id': _supabase.auth.currentUser!.id,
            'message_type': messageType,
            'content': content,
            'reply_to_id': replyToId,
          })
          .select()
          .single();

      return GroupMessage.fromJson(response);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get group transactions
  Future<List<Transaction>> getGroupTransactions(
    String groupId, {
    String? transactionType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      var query =
          _supabase.from('transactions').select().eq('group_id', groupId);

      if (transactionType != null) {
        query = query.eq('transaction_type', transactionType);
      }
      if (startDate != null) {
        query = query.gte('transaction_date', startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.lte('transaction_date', endDate.toIso8601String());
      }

      final response = await query.order('transaction_date', ascending: false);

      return (response as List)
          .map((json) => Transaction.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch transactions: $e');
    }
  }

  // Get financial statistics for a group
  Future<Map<String, dynamic>> getGroupFinancialStats(String groupId) async {
    try {
      final group = await _supabase
          .from('savings_groups')
          .select()
          .eq('id', groupId)
          .single();

      final transactions = await _supabase
          .from('transactions')
          .select()
          .eq('group_id', groupId)
          .eq('status', 'completed');

      double totalContributions = 0;
      double totalPayouts = 0;
      double totalPenalties = 0;

      for (var txn in transactions) {
        final amount = (txn['amount'] as num).toDouble();
        switch (txn['transaction_type']) {
          case 'contribution':
            totalContributions += amount;
            break;
          case 'payout':
            totalPayouts += amount;
            break;
          case 'penalty':
            totalPenalties += amount;
            break;
        }
      }

      final targetAmount = (group['target_amount'] as num?)?.toDouble() ?? 0;
      final completionRate = targetAmount > 0
          ? (totalContributions / targetAmount * 100).clamp(0, 100)
          : 0.0;

      return {
        'total_contributions': totalContributions,
        'total_payouts': totalPayouts,
        'total_penalties': totalPenalties,
        'net_savings': totalContributions - totalPayouts,
        'completion_rate': completionRate,
        'target_amount': targetAmount,
        'total_members': group['total_members'] ?? 0,
      };
    } catch (e) {
      throw Exception('Failed to fetch financial stats: $e');
    }
  }

  // Subscribe to real-time messages
  Stream<GroupMessage> subscribeToMessages(String groupId) {
    return _supabase
        .from('group_messages')
        .stream(primaryKey: ['id'])
        .eq('group_id', groupId)
        .order('created_at')
        .map((data) => GroupMessage.fromJson(data.last));
  }

  // Get group members with user profile data
  Future<List<Map<String, dynamic>>> getGroupMembers(String groupId) async {
    try {
      final response = await _supabase
          .from('group_members')
          .select('''
            *,
            user_profiles!user_id(
              id,
              full_name,
              avatar_url,
              email
            )
          ''')
          .eq('group_id', groupId)
          .order('role', ascending: true)
          .order('total_contributions', ascending: false);

      return (response as List).map((json) {
        final userProfile = json['user_profiles'] as Map<String, dynamic>?;
        return {
          'id': json['id'],
          'user_id': json['user_id'],
          'name': userProfile?['full_name'] ?? 'Unknown User',
          'avatar': userProfile?['avatar_url'] ?? '',
          'email': userProfile?['email'] ?? '',
          'role': json['role'],
          'status': json['status'],
          'total_contributions':
              (json['total_contributions'] as num?)?.toDouble() ?? 0.0,
          'total_shares': json['total_shares'] ?? 0,
          'membership_fee_paid': json['membership_fee_paid'] ?? false,
          'last_contribution_date': json['last_contribution_date'],
          'reliabilityScore': _calculateReliabilityScore(json),
          'contributionStatus': _getContributionStatus(json),
          'isAdmin': json['role'] == 'admin',
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch group members: $e');
    }
  }

  // Calculate reliability score based on contribution history
  int _calculateReliabilityScore(Map<String, dynamic> memberData) {
    final totalContributions =
        (memberData['total_contributions'] as num?)?.toDouble() ?? 0.0;
    final pendingContributions =
        (memberData['pending_contributions'] as num?)?.toDouble() ?? 0.0;
    final penalties = (memberData['penalties'] as num?)?.toDouble() ?? 0.0;

    // Base score of 100
    int score = 100;

    // Reduce score for pending contributions
    if (pendingContributions > 0) {
      score -= 10;
    }

    // Reduce score for penalties
    if (penalties > 0) {
      score -= (penalties / 1000).round().clamp(0, 20);
    }

    // Increase score for consistent contributions
    if (totalContributions > 0 && pendingContributions == 0) {
      score += 5;
    }

    return score.clamp(0, 100);
  }

  // Get contribution status for a member
  String _getContributionStatus(Map<String, dynamic> memberData) {
    final pendingContributions =
        (memberData['pending_contributions'] as num?)?.toDouble() ?? 0.0;
    final lastContributionDate = memberData['last_contribution_date'];

    if (pendingContributions > 0) {
      return 'pending';
    }

    if (lastContributionDate == null) {
      return 'overdue';
    }

    final lastDate = DateTime.parse(lastContributionDate);
    final daysSinceLastContribution =
        DateTime.now().difference(lastDate).inDays;

    if (daysSinceLastContribution > 60) {
      return 'overdue';
    }

    return 'paid';
  }

  // Get group details
  Future<SavingsGroup> getGroupDetails(String groupId) async {
    try {
      final response = await _supabase
          .from('savings_groups')
          .select()
          .eq('id', groupId)
          .single();

      return SavingsGroup.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch group details: $e');
    }
  }
}
