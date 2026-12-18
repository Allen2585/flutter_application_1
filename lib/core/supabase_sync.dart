import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

typedef JsonRow = Map<String, dynamic>;
typedef JsonList = List<JsonRow>;

class SupabaseSync {
  const SupabaseSync._();

  static bool _initialized = false;

  static bool get isReady => _initialized;

  static SupabaseClient? get _client =>
      _initialized ? Supabase.instance.client : null;

  static User? get currentUser => _client?.auth.currentUser;

  static Session? get currentSession => _client?.auth.currentSession;

  static Stream<AuthState>? get authStateChanges =>
      _client?.auth.onAuthStateChange;

  static Future<void> initialize() async {
    if (_initialized || !SupabaseConfig.isConfigured) return;
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase initialize failed: $e');
    }
  }

  // ── Authentication ──────────────────────────────────────────────────────────

  static Future<AuthResponse?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required String faith,
  }) async {
    final client = _client;
    if (client == null) return null;
    return client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: {
        'full_name': fullName.trim(),
        'phone': phone.trim(),
        'faith': faith,
      },
    );
  }

  static Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) return null;
    return client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  static Future<void> signOut() async {
    final client = _client;
    if (client == null) return;
    try {
      await client.auth.signOut();
    } catch (e) {
      debugPrint('Supabase signOut failed: $e');
    }
  }

  // ── Profiles & Accountability State ────────────────────────────────────────

  static Future<JsonRow?> fetchProfile() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      return await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
    } catch (e) {
      debugPrint('Supabase fetchProfile failed: $e');
      return null;
    }
  }

  static Future<void> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? bio,
    String? goal,
    String? faith,
    int? currentDay,
    int? streakDays,
    int? consecutiveMissedDays,
    bool? isAccountLocked,
    DateTime? nightUnlockAt,
    bool clearNightUnlockAt = false,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;

    final JsonRow payload = {};
    if (fullName != null) payload['full_name'] = fullName.trim();
    if (email != null) payload['email'] = email.trim().toLowerCase();
    if (phone != null) payload['phone'] = phone.trim();
    if (bio != null) payload['bio'] = bio.trim();
    if (goal != null) payload['goal'] = goal.trim();
    if (faith != null) payload['faith'] = faith;
    if (currentDay != null) payload['current_day'] = currentDay;
    if (streakDays != null) payload['streak_days'] = streakDays;
    if (consecutiveMissedDays != null) {
      payload['consecutive_missed_days'] = consecutiveMissedDays;
    }
    if (isAccountLocked != null) {
      payload['is_account_locked'] = isAccountLocked;
    }
    if (clearNightUnlockAt) {
      payload['night_unlock_at'] = null;
    } else if (nightUnlockAt != null) {
      payload['night_unlock_at'] = nightUnlockAt.toUtc().toIso8601String();
    }

    if (payload.isEmpty) return;

    try {
      await client.from('profiles').update(payload).eq('id', user.id);
    } catch (e) {
      debugPrint('Supabase updateProfile failed: $e');
    }
  }

  // ── User Settings ──────────────────────────────────────────────────────────

  static Future<JsonRow?> fetchSettings() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      return await client
          .from('user_settings')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
    } catch (e) {
      debugPrint('Supabase fetchSettings failed: $e');
      return null;
    }
  }

  static Future<void> upsertSettings({
    required bool pushNotifications,
    required int morningReminderHour,
    required int morningReminderMinute,
    required int nightReminderHour,
    required int nightReminderMinute,
    required bool soundAndHaptics,
    required bool showDailyQuote,
    required bool privacyBlurEnabled,
    required bool requireAppPin,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    try {
      await client.from('user_settings').upsert({
        'user_id': user.id,
        'push_notifications': pushNotifications,
        'morning_reminder_hour': morningReminderHour,
        'morning_reminder_minute': morningReminderMinute,
        'night_reminder_hour': nightReminderHour,
        'night_reminder_minute': nightReminderMinute,
        'sound_and_haptics': soundAndHaptics,
        'show_daily_quote': showDailyQuote,
        'privacy_blur_enabled': privacyBlurEnabled,
        'require_app_pin': requireAppPin,
      }, onConflict: 'user_id');
    } catch (e) {
      debugPrint('Supabase upsertSettings failed: $e');
    }
  }

  // ── Check-Ins & Missed-Day Surveys ─────────────────────────────────────────

  static Future<JsonList> fetchCheckIns() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return const [];
    try {
      final rows = await client
          .from('check_ins')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      return JsonList.from(rows);
    } catch (e) {
      debugPrint('Supabase fetchCheckIns failed: $e');
      return const [];
    }
  }

  static Future<String?> insertCheckIn({
    required int dayNumber,
    required String period,
    required String mood,
    required bool stayedClean,
    required int urgeLevel,
    required List<String> triggers,
    required String note,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      final row = await client
          .from('check_ins')
          .insert({
            'user_id': user.id,
            'day_number': dayNumber,
            'period': period,
            'mood': mood,
            'stayed_clean': stayedClean,
            'urge_level': urgeLevel,
            'triggers': triggers,
            'note': note.trim(),
          })
          .select('id')
          .single();
      return row['id'] as String?;
    } catch (e) {
      debugPrint('Supabase insertCheckIn failed: $e');
      return null;
    }
  }

  static Future<JsonList> fetchMissedSurveys() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return const [];
    try {
      final rows = await client
          .from('missed_surveys')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      return JsonList.from(rows);
    } catch (e) {
      debugPrint('Supabase fetchMissedSurveys failed: $e');
      return const [];
    }
  }

  static Future<String?> insertMissedSurvey({
    required int dayNumber,
    required String reason,
    required String note,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      final row = await client
          .from('missed_surveys')
          .insert({
            'user_id': user.id,
            'day_number': dayNumber,
            'reason': reason.trim(),
            'note': note.trim(),
          })
          .select('id')
          .single();
      return row['id'] as String?;
    } catch (e) {
      debugPrint('Supabase insertMissedSurvey failed: $e');
      return null;
    }
  }

  // ── Masked Payment Card Metadata ───────────────────────────────────────────

  static Future<JsonList> fetchPaymentMethods() async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return const [];
    try {
      final rows = await client
          .from('payment_methods')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      return JsonList.from(rows);
    } catch (e) {
      debugPrint('Supabase fetchPaymentMethods failed: $e');
      return const [];
    }
  }

  static Future<String?> insertPaymentMethod({
    required String cardholderName,
    required String brand,
    required String last4,
    required int expiryMonth,
    required int expiryYear,
    required String billingEmail,
    required bool isDefault,
    required String verificationStatus,
    required String processorRef,
  }) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return null;
    try {
      if (isDefault) {
        await client
            .from('payment_methods')
            .update({'is_default': false})
            .eq('user_id', user.id);
      }
      final row = await client
          .from('payment_methods')
          .insert({
            'user_id': user.id,
            'cardholder_name': cardholderName.trim(),
            'brand': brand,
            'last4': last4,
            'expiry_month': expiryMonth,
            'expiry_year': expiryYear,
            'billing_email': billingEmail.trim().toLowerCase(),
            'is_default': isDefault,
            'verification_status': verificationStatus,
            'processor_ref': processorRef,
          })
          .select('id')
          .single();
      return row['id'] as String?;
    } catch (e) {
      debugPrint('Supabase insertPaymentMethod failed: $e');
      return null;
    }
  }

  static Future<void> setDefaultPaymentMethod(String cardId) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    try {
      await client
          .from('payment_methods')
          .update({'is_default': false})
          .eq('user_id', user.id);
      await client
          .from('payment_methods')
          .update({'is_default': true})
          .eq('id', cardId)
          .eq('user_id', user.id);
    } catch (e) {
      debugPrint('Supabase setDefaultPaymentMethod failed: $e');
    }
  }

  static Future<void> deletePaymentMethod(String cardId) async {
    final client = _client;
    final user = currentUser;
    if (client == null || user == null) return;
    try {
      await client
          .from('payment_methods')
          .delete()
          .eq('id', cardId)
          .eq('user_id', user.id);
    } catch (e) {
      debugPrint('Supabase deletePaymentMethod failed: $e');
    }
  }

  // ── Admin Validation & Survey Inbox ────────────────────────────────────────

  static Future<JsonList> fetchValidationEvents() async {
    final client = _client;
    if (client == null || currentUser == null) return const [];
    try {
      // RLS returns rows only when the signed-in profile has is_admin = true.
      final rows = await client
          .from('validation_events')
          .select()
          .order('created_at', ascending: false)
          .limit(200);
      return JsonList.from(rows);
    } catch (e) {
      debugPrint('Supabase fetchValidationEvents failed: $e');
      return const [];
    }
  }

  static Future<void> logValidationEvent({
    required String userEmail,
    required String stage,
    required String status,
    required String title,
    required String summary,
    required Map<String, String> details,
  }) async {
    final client = _client;
    if (client == null) return;
    try {
      // Do NOT chain .select() here: non-admin users cannot SELECT this table.
      await client.from('validation_events').insert({
        'user_id': currentUser?.id,
        'user_email': userEmail.trim().isEmpty ? 'unknown' : userEmail.trim(),
        'stage': stage,
        'status': status,
        'title': title,
        'summary': summary,
        'details': details,
      });
    } catch (e) {
      debugPrint('Supabase logValidationEvent failed: $e');
    }
  }

  static Future<void> clearValidationEvents() async {
    final client = _client;
    if (client == null || currentUser == null) return;
    try {
      await client
          .from('validation_events')
          .delete()
          .neq('id', '00000000-0000-0000-0000-000000000000');
    } catch (e) {
      debugPrint('Supabase clearValidationEvents failed: $e');
    }
  }
  // ── Password Reset & Google Sign-In ────────────────────────────────────────

  static const String mobileRedirectUrl = 'io.steadfast.app://login-callback';

  static String? get _redirectUrl =>
      kIsWeb ? Uri.base.origin : mobileRedirectUrl;

  static Future<void> resetPasswordForEmail(String email) async {
    final client = _client;
    if (client == null) {
      throw const AuthException('Supabase is not initialized yet.');
    }
    await client.auth.resetPasswordForEmail(
      email.trim().toLowerCase(),
      redirectTo: _redirectUrl,
    );
  }

  static Future<UserResponse> updatePassword(String newPassword) async {
    final client = _client;
    if (client == null) {
      throw const AuthException('Supabase is not initialized yet.');
    }
    return client.auth.updateUser(UserAttributes(password: newPassword));
  }

  static Future<bool> signInWithGoogle() async {
    final client = _client;
    if (client == null) {
      throw const AuthException('Supabase is not initialized yet.');
    }
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: _redirectUrl,
    );
  }
}
