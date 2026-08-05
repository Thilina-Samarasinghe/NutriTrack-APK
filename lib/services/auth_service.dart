import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // ──────────────────────────────────────────
  // Sign Up
  // ──────────────────────────────────────────
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await _client.auth.signUp(email: email, password: password, data: data);
  }

  // ──────────────────────────────────────────
  // Sign In
  // ──────────────────────────────────────────
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // ──────────────────────────────────────────
  // Sign Out
  // ──────────────────────────────────────────
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  // ──────────────────────────────────────────
  // Password Reset
  // ──────────────────────────────────────────
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }
  // ──────────────────────────────────────────
  // Update User (Password)
  // ──────────────────────────────────────────
  Future<UserResponse> updatePassword(String password) async {
    return await _client.auth.updateUser(
      UserAttributes(password: password),
    );
  }
}
