import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

/// Service for managing group meetings
/// Handles scheduling, updating, and retrieving meeting information
class MeetingsService {
  static MeetingsService? _instance;
  static MeetingsService get instance => _instance ??= MeetingsService._();

  MeetingsService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// Schedule a new meeting for a group
  Future<Map<String, dynamic>> scheduleMeeting({
    required String groupId,
    required String title,
    required DateTime meetingDate,
    String? description,
    String? location,
  }) async {
    try {
      final currentUserId = _client.auth.currentUser?.id;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      final response = await _client
          .from('group_meetings')
          .insert({
            'group_id': groupId,
            'title': title,
            'description': description,
            'location': location,
            'meeting_date': meetingDate.toIso8601String(),
            'created_by': currentUserId,
            'status': 'scheduled',
            'attendees': <String>[], // Empty array initially
          })
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to schedule meeting: $e');
    }
  }

  /// Get all meetings for a group
  Future<List<Map<String, dynamic>>> getGroupMeetings({
    required String groupId,
    bool upcomingOnly = false,
  }) async {
    try {
      var query = _client.from('group_meetings').select('''
            *,
            user_profiles!group_meetings_created_by_fkey(
              full_name,
              avatar_url
            )
          ''').eq('group_id', groupId).order('meeting_date', ascending: true);

      final response = await query;
      final responseList = (response as List);

      // Filter upcoming meetings in code if needed
      final filteredList = upcomingOnly
          ? responseList.where((json) {
              final meetingDate = DateTime.parse(json['meeting_date']);
              return meetingDate.isAfter(DateTime.now());
            }).toList()
          : responseList;

      return filteredList.map((json) {
        final creatorData = json['user_profiles'] as Map<String, dynamic>?;
        return <String, dynamic>{
          ...json,
          'creator_name': creatorData?['full_name'] ?? 'Unknown',
          'creator_avatar': creatorData?['avatar_url'],
        };
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch meetings: $e');
    }
  }

  /// Get upcoming meetings for a group
  Future<List<Map<String, dynamic>>> getUpcomingMeetings({
    required String groupId,
    int limit = 5,
  }) async {
    try {
      final now = DateTime.now();

      final response = await _client
          .from('group_meetings')
          .select('''
            *,
            user_profiles!group_meetings_created_by_fkey(
              full_name,
              avatar_url
            )
          ''')
          .eq('group_id', groupId)
          .eq('status', 'scheduled')
          .order('meeting_date', ascending: true);

      // Filter upcoming meetings in code
      final allMeetings = (response as List)
          .where((json) {
            final meetingDate = DateTime.parse(json['meeting_date']);
            return meetingDate.isAfter(now);
          })
          .take(limit)
          .map((json) {
            final creatorData = json['user_profiles'] as Map<String, dynamic>?;
            return <String, dynamic>{
              ...json,
              'creator_name': creatorData?['full_name'] ?? 'Unknown',
              'creator_avatar': creatorData?['avatar_url'],
            };
          })
          .toList();

      return allMeetings;
    } catch (e) {
      throw Exception('Failed to fetch upcoming meetings: $e');
    }
  }

  /// Update an existing meeting
  Future<Map<String, dynamic>> updateMeeting({
    required String meetingId,
    String? title,
    String? description,
    String? location,
    DateTime? meetingDate,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (title != null) updates['title'] = title;
      if (description != null) updates['description'] = description;
      if (location != null) updates['location'] = location;
      if (meetingDate != null) {
        updates['meeting_date'] = meetingDate.toIso8601String();
      }
      if (status != null) updates['status'] = status;

      final response = await _client
          .from('group_meetings')
          .update(updates)
          .eq('id', meetingId)
          .select()
          .single();

      return response;
    } catch (e) {
      throw Exception('Failed to update meeting: $e');
    }
  }

  /// Cancel a meeting
  Future<void> cancelMeeting({required String meetingId}) async {
    try {
      await _client.from('group_meetings').update({
        'status': 'cancelled',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', meetingId);
    } catch (e) {
      throw Exception('Failed to cancel meeting: $e');
    }
  }

  /// Record attendance for a meeting
  Future<void> recordAttendance({
    required String meetingId,
    required String userId,
  }) async {
    try {
      // Get current attendees
      final meeting = await _client
          .from('group_meetings')
          .select('attendees')
          .eq('id', meetingId)
          .single();

      final List<String> attendees =
          List<String>.from(meeting['attendees'] ?? []);

      // Add user if not already in list
      if (!attendees.contains(userId)) {
        attendees.add(userId);

        await _client.from('group_meetings').update({
          'attendees': attendees,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', meetingId);
      }
    } catch (e) {
      throw Exception('Failed to record attendance: $e');
    }
  }

  /// Get meeting details by ID
  Future<Map<String, dynamic>> getMeetingDetails({
    required String meetingId,
  }) async {
    try {
      final response = await _client.from('group_meetings').select('''
            *,
            user_profiles!group_meetings_created_by_fkey(
              full_name,
              avatar_url,
              email
            )
          ''').eq('id', meetingId).single();

      final creatorData = response['user_profiles'] as Map<String, dynamic>?;
      return {
        ...response,
        'creator_name': creatorData?['full_name'] ?? 'Unknown',
        'creator_avatar': creatorData?['avatar_url'],
        'creator_email': creatorData?['email'],
      };
    } catch (e) {
      throw Exception('Failed to fetch meeting details: $e');
    }
  }

  /// Check if user has permission to manage meeting
  Future<bool> canManageMeeting({
    required String meetingId,
    required String userId,
  }) async {
    try {
      final meeting = await _client
          .from('group_meetings')
          .select('created_by, group_id')
          .eq('id', meetingId)
          .single();

      // User can manage if they created the meeting
      if (meeting['created_by'] == userId) {
        return true;
      }

      // Or if they're an admin of the group
      final memberResponse = await _client
          .from('group_members')
          .select('role')
          .eq('group_id', meeting['group_id'])
          .eq('user_id', userId)
          .maybeSingle();

      return memberResponse?['role'] == 'admin';
    } catch (e) {
      return false;
    }
  }
}
