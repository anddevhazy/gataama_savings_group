import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';

/// Authentication service for Gataama Group Investment Savings Group app
/// Handles signup, signin, signout, and user profile operations
class AuthService {
  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService._();

  AuthService._();

  SupabaseClient get _client => SupabaseService.instance.client;

  /// Get current authenticated user
  User? get currentUser => _client.auth.currentUser;

  /// Get current user ID
  String? get currentUserId => currentUser?.id;

  /// Check if user is authenticated
  bool get isAuthenticated => currentUser != null;

  /// Sign up new user with email and password
  /// Creates user in auth.users and triggers automatic profile creation
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    try {
      // Create the user in Supabase Auth
      // The on_auth_user_created trigger will automatically create the user_profiles entry
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone_number': phoneNumber ?? '',
          'avatar_url': avatarUrl ??
              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&h=200&fit=crop',
        },
      );

      return response;
    } catch (error) {
      throw Exception('Sign up failed: $error');
    }
  }

  /// Sign up new user with phone number
  /// Sends OTP to the provided phone number for verification
  Future<void> signUpWithPhone({
    required String phoneNumber,
    required String fullName,
  }) async {
    try {
      // Send OTP to phone number
      await _client.auth.signInWithOtp(
        phone: phoneNumber,
        data: {
          'full_name': fullName,
        },
      );
    } catch (error) {
      throw Exception('Phone signup failed: $error');
    }
  }

  /// Verify OTP and complete phone authentication
  /// Creates user profile automatically on successful verification
  Future<AuthResponse> verifyOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        phone: phoneNumber,
        token: otp,
        type: OtpType.sms,
      );

      return response;
    } catch (error) {
      throw Exception('OTP verification failed: $error');
    }
  }

  /// Resend OTP to phone number
  Future<void> resendOTP({required String phoneNumber}) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phoneNumber,
      );
    } catch (error) {
      throw Exception('Failed to resend OTP: $error');
    }
  }

  /// Sign in with phone number (sends OTP)
  Future<void> signInWithPhone({required String phoneNumber}) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phoneNumber,
      );
    } catch (error) {
      throw Exception('Phone signin failed: $error');
    }
  }

  /// Sign in existing user with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Use Supabase's secure authentication
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      return response;
    } catch (error) {
      throw Exception('Sign in failed: $error');
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw Exception('Sign out failed: $error');
    }
  }

  /// Send password reset email
  Future<void> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (error) {
      throw Exception('Password reset failed: $error');
    }
  }

  /// Update user password
  Future<UserResponse> updatePassword({required String newPassword}) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response;
    } catch (error) {
      throw Exception('Password update failed: $error');
    }
  }

  /// Get user profile by ID
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (error) {
      throw Exception('Get user profile failed: $error');
    }
  }

  /// Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    if (!isAuthenticated) return null;
    try {
      return await getUserProfile(currentUserId!);
    } catch (error) {
      throw Exception('Get current user profile failed: $error');
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateUserProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? avatarUrl,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (fullName != null) updates['full_name'] = fullName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;

      final response = await _client
          .from('user_profiles')
          .update(updates)
          .eq('id', userId)
          .select()
          .single();
      return response;
    } catch (error) {
      throw Exception('Update user profile failed: $error');
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Check if email exists
  Future<bool> emailExists(String email) async {
    try {
      final response = await _client
          .from('user_profiles')
          .select('id')
          .eq('email', email)
          .maybeSingle();
      return response != null;
    } catch (error) {
      return false;
    }
  }
}
