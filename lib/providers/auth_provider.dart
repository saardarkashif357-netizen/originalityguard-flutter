import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_config.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _client = Supabase.instance.client;
  AppUser? currentUser;
  bool loading = false;

  bool get _demoMode =>
      AppConfig.supabaseUrl.contains('YOUR_PROJECT_REF') ||
      AppConfig.supabaseAnonKey.contains('YOUR_SUPABASE_ANON_KEY');

  AppUser _demoUser(String role) {
    if (role == 'admin') {
      return AppUser(
        id: 'demo-admin',
        name: 'Admin User',
        email: 'admin@og.test',
        role: 'admin',
        regNo: 'ADMIN-001',
      );
    }
    if (role == 'teacher') {
      return AppUser(
        id: 'demo-teacher',
        name: 'Teacher User',
        email: 'teacher@og.test',
        role: 'teacher',
        regNo: 'TCH-001',
      );
    }
    return AppUser(
      id: 'demo-student',
      name: 'Student User',
      email: 'student@og.test',
      role: 'student',
      regNo: 'SP24-BSE-004',
    );
  }

  Future<void> loadCurrentUser() async {
    if (_demoMode) {
      currentUser = null;
      notifyListeners();
      return;
    }

    final user = _client.auth.currentUser;
    if (user == null) {
      currentUser = null;
      notifyListeners();
      return;
    }

    final profile = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
    currentUser = profile == null ? null : AppUser.fromMap(profile);
    notifyListeners();
  }

  Future<void> login({required String role, required String email, required String password}) async {
    loading = true;
    notifyListeners();

    try {
      if (_demoMode) {
        if (password != AppConfig.demoPassword) {
          throw Exception('Wrong demo password');
        }
        currentUser = _demoUser(role);
        return;
      }

      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null) throw Exception('Invalid login');

      final profile = await _client.from('profiles').select().eq('id', user.id).maybeSingle();
      if (profile == null) throw Exception('Profile not found');

      final appUser = AppUser.fromMap(profile);
      if (appUser.role != role) {
        await _client.auth.signOut();
        throw Exception('Selected role does not match this account');
      }

      currentUser = appUser;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (!_demoMode) {
      await _client.auth.signOut();
    }
    currentUser = null;
    notifyListeners();
  }
}
