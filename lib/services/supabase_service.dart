import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  static String? _supabaseUrl;
  static String? _supabaseAnonKey;

  // Initialize Supabase - call this in main()
  static Future<void> initialize() async {
    try {
      // Load environment variables from env.json
      final String envJsonString = await rootBundle.loadString('env.json');
      final Map<String, dynamic> envJson = json.decode(envJsonString);

      _supabaseUrl = envJson['SUPABASE_URL'] as String?;
      _supabaseAnonKey = envJson['SUPABASE_ANON_KEY'] as String?;

      if (_supabaseUrl == null ||
          _supabaseAnonKey == null ||
          _supabaseUrl!.isEmpty ||
          _supabaseAnonKey!.isEmpty) {
        throw Exception(
            'SUPABASE_URL and SUPABASE_ANON_KEY must be defined in env.json');
      }

      await Supabase.initialize(
        url: _supabaseUrl!,
        anonKey: _supabaseAnonKey!,
      );
    } catch (e) {
      throw Exception('Failed to initialize Supabase: $e');
    }
  }

  // Get Supabase client
  SupabaseClient get client => Supabase.instance.client;

  // =========================
  // Edge Function: Get User Profile
  // =========================
  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await client.functions.invoke(
        'getUserProfile', // edge function name
        body: {'user_id': 5}, // pass your data here
      );
      print('getUserProfile response: ${response.data}');

      // The data is already decoded JSON
      return response.data as Map<String, dynamic>;
    } catch (e) {
      // Any network or function error
      throw Exception('Failed to fetch user profile: $e');
    }
  }
}
