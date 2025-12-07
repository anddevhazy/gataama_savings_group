import 'package:supabase_flutter/supabase_flutter.dart';

import './supabase_service.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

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
    String? passwordHash,
  }) async {
    try {
      // 1. Create the user in Supabase Auth
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': fullName,
          'phone_number': phoneNumber ?? '',
          'avatar_url': avatarUrl ??
              'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&h=200&fit=crop',
          'role': 'member',
          'account_status': 0,
          if (passwordHash != null) 'hash': passwordHash,
        },
      );

      // 2. Insert user data into auto-increment profiles table
      await _client.from('profiles').insert({
        'full_name': fullName,
        'email': email,
        'phone': phoneNumber ?? '',
        'avatar': avatarUrl ??
            'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&h=200&fit=crop',
        'hash': passwordHash,
        'role': 'member',
        'account_status': 0,
      });

      return response;
    } catch (error) {
      throw Exception('Sign up failed: $error');
    }
  }

  /// Sign in existing user with email and password
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // 1. Hash the password to compare with the stored hash
      final passwordHash = sha256.convert(utf8.encode(password)).toString();

      // 2. Fetch user profile matching email and hash
      final profile = await _client
          .from('profiles')
          .select()
          .eq('email', email)
          .eq('hash', passwordHash)
          .maybeSingle();

      if (profile == null) {
        throw Exception('Invalid email or password');
      }

      // 3. Return user profile
      return {
        'profile': profile,
      };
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
