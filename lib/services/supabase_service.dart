import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/config/app_config.dart';
import '../features/profile/domain/models/app_user.dart';

class SupabaseService {
  SupabaseService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _secureStorage;
  bool _initialized = false;

  bool get isConfigured => AppConfig.instance.isSupabaseConfigured;

  SupabaseClient? get client => _initialized ? Supabase.instance.client : null;

  Future<void> init() async {
    if (!isConfigured) {
      debugPrint('[Supabase] Non configurato - modalità offline per auth/sync');
      return;
    }
    await Supabase.initialize(
      url: AppConfig.instance.supabaseUrl,
      anonKey: AppConfig.instance.supabaseAnonKey,
    );
    _initialized = true;
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await _persistSession(session);
    }
  }

  Future<AppUser?> getCurrentUser() async {
    if (!_initialized) return null;
    final user = client!.auth.currentUser;
    if (user == null) return null;
    try {
      final profile = await client!
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      return AppUser.fromSupabase(user.toJson(), profile: profile);
    } catch (e) {
      return AppUser.fromSupabase(user.toJson());
    }
  }

  Future<AppUser> signInAnonymously() async {
    if (!_initialized) {
      return const AppUser(id: 'local', isAnonymous: true);
    }
    final response = await client!.auth.signInAnonymously();
    final user = response.user!;
    await _ensureProfile(user.id);
    return AppUser.fromSupabase(user.toJson(), profile: null);
  }

  Future<AppUser> signInWithEmail(String email, String password) async {
    if (!_initialized) throw StateError('Supabase non configurato');
    final response = await client!.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return AppUser.fromSupabase(response.user!.toJson());
  }

  Future<AppUser> signUpWithEmail(String email, String password, String displayName) async {
    if (!_initialized) throw StateError('Supabase non configurato');
    final response = await client!.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': displayName},
    );
    final user = response.user!;
    await _ensureProfile(user.id, displayName: displayName);
    return AppUser.fromSupabase(user.toJson(), profile: {'display_name': displayName});
  }

  Future<void> signOut() async {
    if (_initialized) await client!.auth.signOut();
    await _secureStorage.delete(key: 'supabase_session');
  }

  Future<void> _ensureProfile(String userId, {String? displayName}) async {
    if (!_initialized) return;
    await client!.from('profiles').upsert({
      'id': userId,
      'display_name': displayName,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _persistSession(Session session) async {
    await _secureStorage.write(key: 'supabase_session', value: session.accessToken);
  }
}
