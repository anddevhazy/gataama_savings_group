import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseService? _instance;
  static SupabaseService get instance => _instance ??= SupabaseService._();

  SupabaseService._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  // Initialize Supabase - call this in main()
  static Future<void> initialize() async {
    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception(
          'SUPABASE_URL and SUPABASE_ANON_KEY must be defined using --dart-define.');
    }

    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  // Get Supabase client
  SupabaseClient get client => Supabase.instance.client;

  // =========================
  // Edge Function: Get User Profile
  // =========================
  Future<Map<String, dynamic>> getUserProfile(int userId) async {
  try {
    final response = await client.functions.invoke(
      'getUserProfile',           // edge function name
      body: {'user_id': 5},  // pass your data here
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
