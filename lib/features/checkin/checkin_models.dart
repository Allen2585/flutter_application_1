import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/notification_service.dart';
import '../../core/app_theme.dart';
import '../../core/supabase_sync.dart';

enum CheckInPeriod {
  morning(
    'morning',
    'Morning Check-In',
    'Anchor your focus for the day ahead.',
    Icons.wb_sunny_rounded,
  ),
  night(
    'night',
    'Night Check-In',
    'Review your day honestly before rest.',
    Icons.nightlight_round,
  );

  const CheckInPeriod(this.dbValue, this.label, this.subtitle, this.icon);
  final String dbValue;
  final String label;
  final String subtitle;
  final IconData icon;

  static CheckInPeriod fromDb(String? value) {
    return value == 'night' ? CheckInPeriod.night : CheckInPeriod.morning;
  }
}

enum MoodOption {
  steady('Steady', Icons.sentiment_satisfied_rounded, AppColors.emeraldBright),
  grateful('Grateful', Icons.favorite_rounded, Color(0xFF38BDF8)),
  hopeful('Hopeful', Icons.wb_twilight_rounded, AppColors.amber),
  tempted('Tempted', Icons.warning_amber_rounded, Color(0xFFFB923C)),
  stressed('Stressed', Icons.bolt_rounded, AppColors.rose),
  tired('Tired', Icons.bedtime_rounded, AppColors.slateMissed);

  const MoodOption(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static MoodOption fromDb(String? value) {
    if (value == null) return MoodOption.steady;
    final lower = value.toLowerCase();
    for (final m in MoodOption.values) {
      if (m.name.toLowerCase() == lower || m.label.toLowerCase() == lower) {
        return m;
      }
    }
    return MoodOption.steady;
  }
}

enum DayOutcome { complete, partial, missed }

enum FaithTradition {
  christianity(
    'Christianity',
    'Scripture-rooted accountability & grace',
    'Start today anchored: ask for strength for just this morning, not the whole month. '
        'Honesty in small moments protects consistency in hard ones.',
  ),
  islam(
    'Islam',
    'Sabr, tawbah & daily remembrance',
    'Renew your niyyah (intention) this morning. Consistency in small righteous habits '
        'builds steadiness of heart through every urge.',
  ),
  judaism(
    'Judaism',
    'Teshuvah, reflection & daily discipline',
    'Meet today with honest self-accounting. Returning quickly after any stumble is strength, '
        'not weakness—begin fresh with clear purpose.',
  ),
  buddhism(
    'Buddhism',
    'Mindfulness, non-attachment & clarity',
    'Notice urges as passing weather rather than commands. Pause, take three slow breaths, '
        'and choose your next action with calm awareness.',
  ),
  hinduism(
    'Hinduism',
    'Self-mastery, dharma & steady focus',
    'A calm mind grows through daily practice. Honor your commitment one deliberate hour at a time '
        'and release restlessness through breath and focus.',
  ),
  secular(
    'Secular / Mindfulness',
    'Evidence-based habits & self-honesty',
    'Urges peak and pass within minutes when observed without acting. Name what triggered the pull, '
        'step away from the cue, and protect your next 15 minutes.',
  );

  const FaithTradition(this.label, this.subtitle, this.dailyReflection);
  final String label;
  final String subtitle;
  final String dailyReflection;

  static FaithTradition fromDb(String? value) {
    if (value == null) return FaithTradition.christianity;
    final lower = value.toLowerCase();
    for (final f in FaithTradition.values) {
      if (f.name.toLowerCase() == lower || f.label.toLowerCase() == lower) {
        return f;
      }
    }
    return FaithTradition.christianity;
  }
}

enum ValidationStage {
  signUp('sign_up', 'Sign Up', Icons.person_add_alt_1_rounded),
  signIn('sign_in', 'Sign In', Icons.login_rounded),
  signOut('sign_out', 'Sign Out', Icons.logout_rounded),
  profileEdit('profile_edit', 'Profile Edit', Icons.manage_accounts_rounded),
  settings('settings', 'App Settings', Icons.settings_rounded),
  survey('survey', 'Check-In Survey', Icons.assignment_turned_in_rounded),
  missedSurvey('missed_survey', 'Missed Survey', Icons.cloud_outlined),
  paymentCard('payment_card', 'Payment Card', Icons.credit_card_rounded);

  const ValidationStage(this.dbValue, this.label, this.icon);
  final String dbValue;
  final String label;
  final IconData icon;

  static ValidationStage fromDb(String? value) {
    for (final s in ValidationStage.values) {
      if (s.dbValue == value) return s;
    }
    return ValidationStage.profileEdit;
  }
}

enum ValidationStatus {
  passed('passed', 'Validated', AppColors.emeraldBright),
  warning('warning', 'Warning', AppColors.amber),
  failed('failed', 'Failed', AppColors.rose),
  info('info', 'Updated', Color(0xFF38BDF8));

  const ValidationStatus(this.dbValue, this.label, this.color);
  final String dbValue;
  final String label;
  final Color color;

  static ValidationStatus fromDb(String? value) {
    for (final s in ValidationStatus.values) {
      if (s.dbValue == value) return s;
    }
    return ValidationStatus.info;
  }
}

class CheckInEntry {
  const CheckInEntry({
    required this.id,
    required this.dayNumber,
    required this.period,
    required this.mood,
    required this.stayedClean,
    required this.urgeLevel,
    required this.triggers,
    required this.note,
    required this.timestamp,
  });

  final String id;
  final int dayNumber;
  final CheckInPeriod period;
  final MoodOption mood;
  final bool stayedClean;
  final int urgeLevel;
  final List<String> triggers;
  final String note;
  final DateTime timestamp;
}

class MissedDaySurvey {
  const MissedDaySurvey({
    required this.id,
    required this.dayNumber,
    required this.reason,
    required this.note,
    required this.timestamp,
  });

  final String id;
  final int dayNumber;
  final String reason;
  final String note;
  final DateTime timestamp;
}

class DailyQuote {
  const DailyQuote({
    required this.tag,
    required this.text,
    required this.author,
  });

  final String tag;
  final String text;
  final String author;
}

class EbookItem {
  const EbookItem({
    required this.title,
    required this.author,
    required this.category,
    required this.chapterLabel,
    required this.progress,
    required this.isOwned,
    required this.priceLabel,
  });

  final String title;
  final String author;
  final String category;
  final String chapterLabel;
  final double progress;
  final bool isOwned;
  final String priceLabel;
}

class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.bio,
    required this.goal,
    required this.faith,
    this.isEmailVerified = false,
  });

  final String fullName;
  final String email;
  final String phone;
  final String bio;
  final String goal;
  final FaithTradition faith;
  final bool isEmailVerified;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SM';
    if (parts.length == 1) {
      return parts.first
          .substring(0, math.min(2, parts.first.length))
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? bio,
    String? goal,
    FaithTradition? faith,
    bool? isEmailVerified,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      goal: goal ?? this.goal,
      faith: faith ?? this.faith,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }
}

class AppSettings {
  const AppSettings({
    this.pushNotifications = true,
    this.morningReminder = const TimeOfDay(hour: 7, minute: 0),
    this.nightReminder = const TimeOfDay(hour: 21, minute: 30),
    this.soundAndHaptics = true,
    this.showDailyQuote = true,
    this.privacyBlurEnabled = false,
    this.requireAppPin = false,
  });

  final bool pushNotifications;
  final TimeOfDay morningReminder;
  final TimeOfDay nightReminder;
  final bool soundAndHaptics;
  final bool showDailyQuote;
  final bool privacyBlurEnabled;
  final bool requireAppPin;

  AppSettings copyWith({
    bool? pushNotifications,
    TimeOfDay? morningReminder,
    TimeOfDay? nightReminder,
    bool? soundAndHaptics,
    bool? showDailyQuote,
    bool? privacyBlurEnabled,
    bool? requireAppPin,
  }) {
    return AppSettings(
      pushNotifications: pushNotifications ?? this.pushNotifications,
      morningReminder: morningReminder ?? this.morningReminder,
      nightReminder: nightReminder ?? this.nightReminder,
      soundAndHaptics: soundAndHaptics ?? this.soundAndHaptics,
      showDailyQuote: showDailyQuote ?? this.showDailyQuote,
      privacyBlurEnabled: privacyBlurEnabled ?? this.privacyBlurEnabled,
      requireAppPin: requireAppPin ?? this.requireAppPin,
    );
  }
}

class PaymentCardRecord {
  const PaymentCardRecord({
    required this.id,
    required this.cardholderName,
    required this.brand,
    required this.last4,
    required this.expiryMonth,
    required this.expiryYear,
    required this.billingEmail,
    required this.isDefault,
    required this.verificationStatus,
    required this.processorRef,
  });

  final String id;
  final String cardholderName;
  final String brand;
  final String last4;
  final int expiryMonth;
  final int expiryYear;
  final String billingEmail;
  final bool isDefault;
  final String verificationStatus;
  final String processorRef;

  String get formattedExpiry {
    final mm = expiryMonth.toString().padLeft(2, '0');
    final yy = (expiryYear % 100).toString().padLeft(2, '0');
    return '$mm/$yy';
  }

  PaymentCardRecord copyWith({String? id, bool? isDefault}) {
    return PaymentCardRecord(
      id: id ?? this.id,
      cardholderName: cardholderName,
      brand: brand,
      last4: last4,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      billingEmail: billingEmail,
      isDefault: isDefault ?? this.isDefault,
      verificationStatus: verificationStatus,
      processorRef: processorRef,
    );
  }
}

class ValidationEvent {
  const ValidationEvent({
    required this.id,
    required this.timestamp,
    required this.stage,
    required this.status,
    required this.userEmail,
    required this.title,
    required this.summary,
    required this.details,
  });

  final String id;
  final DateTime timestamp;
  final ValidationStage stage;
  final ValidationStatus status;
  final String userEmail;
  final String title;
  final String summary;
  final Map<String, String> details;
}

class CardValidationResult {
  const CardValidationResult({required this.success, required this.message});

  final bool success;
  final String message;
}

class SteadfastValidators {
  const SteadfastValidators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _nonDigit = RegExp(r'\D');

  static String digitsOnly(String input) => input.replaceAll(_nonDigit, '');

  static String? validateFullName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Enter your email address.';
    if (!_emailPattern.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? validatePhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final digits = digitsOnly(trimmed);
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number (7–15 digits).';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Include both letters and numbers.';
    }
    return null;
  }

  static String detectCardBrand(String rawNumber) {
    final digits = digitsOnly(rawNumber);
    if (digits.startsWith('4')) return 'Visa';
    if (digits.startsWith('34') || digits.startsWith('37')) {
      return 'American Express';
    }
    if (digits.length >= 2) {
      final prefix2 = int.tryParse(digits.substring(0, 2)) ?? 0;
      if (prefix2 >= 51 && prefix2 <= 55) return 'Mastercard';
    }
    if (digits.length >= 4) {
      final prefix4 = int.tryParse(digits.substring(0, 4)) ?? 0;
      if (prefix4 >= 2221 && prefix4 <= 2720) return 'Mastercard';
      if (digits.startsWith('6011')) return 'Discover';
    }
    if (digits.startsWith('65')) return 'Discover';
    return 'Card';
  }

  static bool passesLuhnCheck(String rawNumber) {
    final digits = digitsOnly(rawNumber);
    if (digits.length < 13 || digits.length > 19) return false;
    var sum = 0;
    var doubleDigit = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = digits.codeUnitAt(i) - 48;
      if (doubleDigit) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      doubleDigit = !doubleDigit;
    }
    return sum % 10 == 0;
  }

  static (int month, int year)? parseExpiry(String rawExpiry) {
    final digits = digitsOnly(rawExpiry);
    if (digits.length != 4) return null;
    final month = int.tryParse(digits.substring(0, 2));
    final yy = int.tryParse(digits.substring(2, 4));
    if (month == null || yy == null || month < 1 || month > 12) return null;
    return (month, 2000 + yy);
  }

  static bool isValidExpiry(String rawExpiry) {
    final parsed = parseExpiry(rawExpiry);
    if (parsed == null) return false;
    final (month, year) = parsed;
    final now = DateTime.now();
    return year > now.year || (year == now.year && month >= now.month);
  }

  static bool isValidCvv(String rawCvv, {required String brand}) {
    final digits = digitsOnly(rawCvv);
    final expected = brand == 'American Express' ? 4 : 3;
    return digits.length == expected;
  }
}

class SteadfastStore extends ChangeNotifier {
  SteadfastStore() {
    _initSupabaseListener();
  }

  static const int totalCommitmentDays = 30;
  static const int maxConsecutiveMissedDays = 10;
  static const Duration _defaultNightCooldown = Duration(hours: 12);

  static const List<String> availableTriggers = [
    'Late night scrolling',
    'Stress / anxiety',
    'Boredom',
    'Loneliness',
    'Social media',
    'Fatigue',
    'Conflict',
  ];

  static const List<String> missedReasons = [
    'Forgot / busy schedule',
    'Felt stressed or overwhelmed',
    'Low energy or poor sleep',
    'Traveling / routine changed',
    'Slipped and avoided checking in',
    'Other',
  ];
  static const List<DailyQuote> _quotes = [
    DailyQuote(
      tag: 'DISCIPLINE',
      text: 'Small honest choices repeated morning and night outlast grand promises made once.',
      author: 'Steadfast Daily',
    ),
    DailyQuote(
      tag: 'CLARITY',
      text: 'You do not have to win the next 30 days today—only the hour right in front of you.',
      author: 'Steadfast Daily',
    ),
    DailyQuote(
      tag: 'HONESTY',
      text: 'Naming a trigger out loud strips away half its power before it becomes a habit.',
      author: 'Steadfast Daily',
    ),
    DailyQuote(
      tag: 'RECOVERY',
      text: 'Progress is built by returning quickly after friction, never by hiding from the log.',
      author: 'Steadfast Daily',
    ),
  ];

  static const List<EbookItem> catalogBooks = [
    EbookItem(
      title: 'Rooted for 30 Days',
      author: 'Daniel Okafor',
      category: 'Habit Reset',
      chapterLabel: 'Chapter 3 · Night Routines',
      progress: 0.42,
      isOwned: true,
      priceLabel: 'Free',
    ),
    EbookItem(
      title: 'Quiet the Urge',
      author: 'Amara Mensah',
      category: 'Mindfulness',
      chapterLabel: 'Chapter 1 · Naming Cues',
      progress: 0.15,
      isOwned: true,
      priceLabel: 'Owned',
    ),
    EbookItem(
      title: 'Rebuilding Focus',
      author: 'Samuel Adeyemi',
      category: 'Discipline',
      chapterLabel: 'Preview Available',
      progress: 0.0,
      isOwned: false,
      priceLabel: r'$4.99',
    ),
    EbookItem(
      title: 'Evening Peace Journal',
      author: 'Grace Nwosu',
      category: 'Reflection',
      chapterLabel: 'Preview Available',
      progress: 0.0,
      isOwned: false,
      priceLabel: r'$2.99',
    ),
  ];

  final Map<String, String> _demoCredentials = {};
  final Map<String, Future<String?>> _pendingCardIds = {};
  final math.Random _rng = math.Random.secure();

  StreamSubscription<AuthState>? _authSub;
  Timer? _countdownTimer;
  String? _hydratedUserId;
  bool _isHydrating = false;

  bool _isSignedIn = false;
  bool _isDemoMode = false;
  bool _isAdmin = false;
  bool _isAccountLocked = false;
  int _currentDay = 1;
  int _streakDays = 0;
  int _consecutiveMissedDays = 0;
  int _quoteIndex = 0;
  int _localIdCounter = 1;
  bool _isPasswordRecovery = false;
  Duration _nightUnlockDuration = _defaultNightCooldown;
  DateTime? _nightUnlockAt;

  UserProfile _userProfile = const UserProfile(
    fullName: 'Steadfast Member',
    email: 'member@steadfast.local',
    phone: '',
    bio: 'Building daily discipline one morning and night at a time.',
    goal: 'Complete my first 30 days clean and consistent.',
    faith: FaithTradition.christianity,
  );

  AppSettings _settings = const AppSettings();
  final List<CheckInEntry> _entries = [];
  final List<MissedDaySurvey> _missedSurveys = [];
  final List<PaymentCardRecord> _savedCards = [];
  final List<ValidationEvent> _validationEvents = [];

  // ── Getters ────────────────────────────────────────────────────────────────

  bool get isSignedIn => _isSignedIn;
  bool get isDemoMode => _isDemoMode;
  bool get isAdmin => _isAdmin;
  bool get isCloudMode =>
      !_isDemoMode && SupabaseSync.isReady && SupabaseSync.currentUser != null;
  bool get isAccountLocked => _isAccountLocked;
  UserProfile get userProfile => _userProfile;
  AppSettings get settings => _settings;
  TimeOfDay get morningReminder => _settings.morningReminder;
  FaithTradition get faith => _userProfile.faith;
  int get currentDay => _currentDay;
  int get streakDays => _streakDays;
  int get consecutiveMissedDays => _consecutiveMissedDays;
  bool get isPasswordRecovery => _isPasswordRecovery;
  List<CheckInEntry> get entries => List.unmodifiable(_entries);
  List<MissedDaySurvey> get missedSurveys => List.unmodifiable(_missedSurveys);
  List<PaymentCardRecord> get savedCards => List.unmodifiable(_savedCards);
  List<ValidationEvent> get validationEvents =>
      List.unmodifiable(_validationEvents);

  int get totalSurveyResponses => _entries.length + _missedSurveys.length;

  int get passedValidationCount => _validationEvents
      .where((e) => e.status == ValidationStatus.passed)
      .length;

  int get failedValidationCount => _validationEvents
      .where((e) => e.status == ValidationStatus.failed)
      .length;

  bool get morningDone => isCompleted(CheckInPeriod.morning);
  bool get nightDone => isCompleted(CheckInPeriod.night);

  int get completedTodayCount => (morningDone ? 1 : 0) + (nightDone ? 1 : 0);

  bool get isNightWaitingOnMorning => !nightDone && !morningDone;

  bool get isNightWaitingOnCountdown {
    if (!morningDone || nightDone || _nightUnlockAt == null) return false;
    return DateTime.now().isBefore(_nightUnlockAt!);
  }

  bool get isNightUnlocked =>
      morningDone && !nightDone && !isNightWaitingOnCountdown;

  Duration get _remainingNightCountdown {
    final unlockAt = _nightUnlockAt;
    if (unlockAt == null) return Duration.zero;
    final diff = unlockAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  String get formattedNightCountdown {
    final d = _remainingNightCountdown;
    final hh = d.inHours.toString().padLeft(2, '0');
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  double get nightUnlockProgress {
    if (nightDone || isNightUnlocked) return 1.0;
    final unlockAt = _nightUnlockAt;
    if (unlockAt == null) return 0.0;
    final totalMs = _nightUnlockDuration.inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final elapsedMs = totalMs - _remainingNightCountdown.inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  DayOutcome get todayOutcome {
    if (completedTodayCount == 2) return DayOutcome.complete;
    if (completedTodayCount == 1) return DayOutcome.partial;
    return DayOutcome.missed;
  }

  DailyQuote get activeQuote => _quotes[_quoteIndex % _quotes.length];

  EbookItem get activeReadingBook => catalogBooks.first;

  List<EbookItem> get purchasedVaultBooks =>
      catalogBooks.where((b) => b.isOwned).toList();

  bool isCompleted(CheckInPeriod period) {
    return _entries.any(
      (e) => e.dayNumber == _currentDay && e.period == period,
    );
  }

  bool canCheckIn(CheckInPeriod period) {
    if (_isAccountLocked) return false;
    return switch (period) {
      CheckInPeriod.morning => !morningDone,
      CheckInPeriod.night => isNightUnlocked,
    };
  }

  // ── Lifecycle & Cloud Sync ─────────────────────────────────────────────────

  void _initSupabaseListener() {
    if (!SupabaseSync.isReady) return;

    final existingUser = SupabaseSync.currentUser;
    if (existingUser != null) {
      _isSignedIn = true;
      _isDemoMode = false;
      _applyBasicAuthUser(existingUser);
      unawaited(hydrateFromSupabase());
    }

    _authSub = SupabaseSync.authStateChanges?.listen((authState) {
      final event = authState.event;
      final user = authState.session?.user;
      if (event == AuthChangeEvent.passwordRecovery && user != null) {
        _isDemoMode = false;
        _isSignedIn = true;
        _isPasswordRecovery = true;
        _applyBasicAuthUser(user);
        notifyListeners();
        return;
      }
      if (event == AuthChangeEvent.signedOut) {
        if (!_isDemoMode && _isSignedIn) {
          _clearSessionState();
          notifyListeners();
        }
        return;
      }

      if ((event == AuthChangeEvent.signedIn ||
              event == AuthChangeEvent.tokenRefreshed) &&
          user != null &&
          !_isDemoMode) {
        if (_hydratedUserId != user.id && !_isHydrating) {
          _isSignedIn = true;
          _applyBasicAuthUser(user);
          unawaited(hydrateFromSupabase());
        }
      }
    });
  }

  void _applyBasicAuthUser(User user) {
    final meta = user.userMetadata ?? const {};
    final fullName = ((meta['full_name'] ?? meta['name']) as String?)?.trim();
    final phone = (meta['phone'] as String?)?.trim();
    final faithRaw = meta['faith'] as String?;

    _userProfile = _userProfile.copyWith(
      fullName: (fullName != null && fullName.isNotEmpty)
          ? fullName
          : (user.email?.split('@').first ?? _userProfile.fullName),
      email: user.email ?? _userProfile.email,
      phone: phone ?? _userProfile.phone,
      faith: faithRaw != null
          ? FaithTradition.fromDb(faithRaw)
          : _userProfile.faith,
      isEmailVerified: user.emailConfirmedAt != null,
    );
  }

  Future<void> refreshFromCloud() async {
    if (!isCloudMode) return;
    await hydrateFromSupabase();
  }

  Future<void> hydrateFromSupabase() async {
    final user = SupabaseSync.currentUser;
    if (!SupabaseSync.isReady || user == null || _isDemoMode) return;
    if (_isHydrating) return;

    _isHydrating = true;
    try {
      final results = await Future.wait<dynamic>([
        SupabaseSync.fetchProfile(),
        SupabaseSync.fetchSettings(),
        SupabaseSync.fetchCheckIns(),
        SupabaseSync.fetchMissedSurveys(),
        SupabaseSync.fetchPaymentMethods(),
      ]);

      final profileRow = results[0] as Map<String, dynamic>?;
      final settingsRow = results[1] as Map<String, dynamic>?;
      final checkInRows = results[2] as List<dynamic>;
      final missedRows = results[3] as List<dynamic>;
      final cardRows = results[4] as List<dynamic>;

      if (profileRow != null) {
        _userProfile = UserProfile(
          fullName:
              (profileRow['full_name'] as String?) ?? _userProfile.fullName,
          email:
              (profileRow['email'] as String?) ??
              (user.email ?? _userProfile.email),
          phone: (profileRow['phone'] as String?) ?? '',
          bio: (profileRow['bio'] as String?) ?? '',
          goal: (profileRow['goal'] as String?) ?? '',
          faith: FaithTradition.fromDb(profileRow['faith'] as String?),
          isEmailVerified: user.emailConfirmedAt != null,
        );
        _isAdmin = profileRow['is_admin'] == true;
        _currentDay = ((profileRow['current_day'] as num?)?.toInt() ?? 1).clamp(
          1,
          totalCommitmentDays,
        );
        _streakDays = math.max(
          0,
          (profileRow['streak_days'] as num?)?.toInt() ?? 0,
        );
        _consecutiveMissedDays =
            ((profileRow['consecutive_missed_days'] as num?)?.toInt() ?? 0)
                .clamp(0, maxConsecutiveMissedDays);
        _isAccountLocked = profileRow['is_account_locked'] == true;

        final unlockRaw = profileRow['night_unlock_at'] as String?;
        _nightUnlockAt = unlockRaw == null
            ? null
            : DateTime.tryParse(unlockRaw)?.toLocal();
        _nightUnlockDuration = _defaultNightCooldown;
      }

      if (settingsRow != null) {
        _settings = AppSettings(
          pushNotifications: settingsRow['push_notifications'] == true,
          morningReminder: TimeOfDay(
            hour: ((settingsRow['morning_reminder_hour'] as num?)?.toInt() ?? 7)
                .clamp(0, 23),
            minute:
                ((settingsRow['morning_reminder_minute'] as num?)?.toInt() ?? 0)
                    .clamp(0, 59),
          ),
          nightReminder: TimeOfDay(
            hour: ((settingsRow['night_reminder_hour'] as num?)?.toInt() ?? 21)
                .clamp(0, 23),
            minute:
                ((settingsRow['night_reminder_minute'] as num?)?.toInt() ?? 30)
                    .clamp(0, 59),
          ),
          soundAndHaptics: settingsRow['sound_and_haptics'] != false,
          showDailyQuote: settingsRow['show_daily_quote'] != false,
          privacyBlurEnabled: settingsRow['privacy_blur_enabled'] == true,
          requireAppPin: settingsRow['require_app_pin'] == true,
        );
      }
      NotificationService.instance.syncSchedules(
        enabled: _settings.pushNotifications,
        morningReminder: _settings.morningReminder,
        nightReminder: _settings.nightReminder,
      );

      _entries
        ..clear()
        ..addAll(
          checkInRows.map((row) {
            final rawTriggers = row['triggers'];
            final triggers = rawTriggers is List
                ? rawTriggers.map((e) => e.toString()).toList()
                : <String>[];
            return CheckInEntry(
              id: (row['id'] as String?) ?? _nextLocalId('ci'),
              dayNumber: (row['day_number'] as num?)?.toInt() ?? 1,
              period: CheckInPeriod.fromDb(row['period'] as String?),
              mood: MoodOption.fromDb(row['mood'] as String?),
              stayedClean: row['stayed_clean'] != false,
              urgeLevel: (row['urge_level'] as num?)?.toInt() ?? 1,
              triggers: triggers,
              note: (row['note'] as String?) ?? '',
              timestamp: _parseDateTime(row['created_at']),
            );
          }),
        );

      _missedSurveys
        ..clear()
        ..addAll(
          missedRows.map(
            (row) => MissedDaySurvey(
              id: (row['id'] as String?) ?? _nextLocalId('ms'),
              dayNumber: (row['day_number'] as num?)?.toInt() ?? 1,
              reason: (row['reason'] as String?) ?? '',
              note: (row['note'] as String?) ?? '',
              timestamp: _parseDateTime(row['created_at']),
            ),
          ),
        );

      _savedCards
        ..clear()
        ..addAll(
          cardRows.map(
            (row) => PaymentCardRecord(
              id: (row['id'] as String?) ?? _nextLocalId('card'),
              cardholderName: (row['cardholder_name'] as String?) ?? '',
              brand: (row['brand'] as String?) ?? 'Card',
              last4: (row['last4'] as String?) ?? '0000',
              expiryMonth: (row['expiry_month'] as num?)?.toInt() ?? 1,
              expiryYear: (row['expiry_year'] as num?)?.toInt() ?? 2030,
              billingEmail: (row['billing_email'] as String?) ?? '',
              isDefault: row['is_default'] == true,
              verificationStatus:
                  (row['verification_status'] as String?) ?? 'Validated',
              processorRef: (row['processor_ref'] as String?) ?? '',
            ),
          ),
        );

      if (_isAdmin) {
        final eventRows = await SupabaseSync.fetchValidationEvents();
        _validationEvents
          ..clear()
          ..addAll(
            eventRows.map((row) {
              final rawDetails = row['details'];
              final details = <String, String>{};
              if (rawDetails is Map) {
                rawDetails.forEach((key, value) {
                  details[key.toString()] = value.toString();
                });
              }
              return ValidationEvent(
                id: (row['id'] as String?) ?? _nextLocalId('ev'),
                timestamp: _parseDateTime(row['created_at']),
                stage: ValidationStage.fromDb(row['stage'] as String?),
                status: ValidationStatus.fromDb(row['status'] as String?),
                userEmail: (row['user_email'] as String?) ?? 'unknown',
                title: (row['title'] as String?) ?? '',
                summary: (row['summary'] as String?) ?? '',
                details: details,
              );
            }),
          );
      } else {
        _validationEvents.clear();
      }

      _hydratedUserId = user.id;
      _syncCountdownTimer();
      notifyListeners();
    } finally {
      _isHydrating = false;
    }
  }

  void _clearSessionState() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _hydratedUserId = null;
    _isSignedIn = false;
    _isPasswordRecovery = false;
    _isDemoMode = false;
    _isAdmin = false;
    _isAccountLocked = false;
    _currentDay = 1;
    _streakDays = 0;
    _consecutiveMissedDays = 0;
    _nightUnlockAt = null;
    _nightUnlockDuration = _defaultNightCooldown;
    _entries.clear();
    _missedSurveys.clear();
    _savedCards.clear();
    _validationEvents.clear();
    _pendingCardIds.clear();
    _settings = const AppSettings();
    _userProfile = const UserProfile(
      fullName: 'Steadfast Member',
      email: 'member@steadfast.local',
      phone: '',
      bio: 'Building daily discipline one morning and night at a time.',
      goal: 'Complete my first 30 days clean and consistent.',
      faith: FaithTradition.christianity,
    );
  }

  void _syncCountdownTimer() {
    if (isNightWaitingOnCountdown) {
      _countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!isNightWaitingOnCountdown) {
          timer.cancel();
          _countdownTimer = null;
        }
        notifyListeners();
      });
    } else {
      _countdownTimer?.cancel();
      _countdownTimer = null;
    }
  }

  DateTime _parseDateTime(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
    }
    return DateTime.now();
  }

  String _nextLocalId(String prefix) {
    final n = _localIdCounter++;
    return '${prefix}_${DateTime.now().microsecondsSinceEpoch}_$n';
  }

  String _makeDemoToken() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final buf = StringBuffer('tok_sim_');
    for (var i = 0; i < 12; i++) {
      buf.write(chars[_rng.nextInt(chars.length)]);
    }
    return buf.toString();
  }

  void _recordEvent({
    required ValidationStage stage,
    required ValidationStatus status,
    required String userEmail,
    required String title,
    required String summary,
    required Map<String, String> details,
    bool forceCloudLog = false,
  }) {
    final event = ValidationEvent(
      id: _nextLocalId('ev'),
      timestamp: DateTime.now(),
      stage: stage,
      status: status,
      userEmail: userEmail.trim().isEmpty ? 'unknown' : userEmail.trim(),
      title: title,
      summary: summary,
      details: details,
    );
    _validationEvents.insert(0, event);

    final canSendToCloud = forceCloudLog ? SupabaseSync.isReady : isCloudMode;
    if (canSendToCloud) {
      unawaited(
        SupabaseSync.logValidationEvent(
          userEmail: event.userEmail,
          stage: stage.dbValue,
          status: status.dbValue,
          title: title,
          summary: summary,
          details: details,
        ),
      );
    }
  }

  // ── Authentication ─────────────────────────────────────────────────────────

  Future<String?> signUp({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required FaithTradition faith,
    required bool acceptedTerms,
  }) async {
    final nameError = SteadfastValidators.validateFullName(fullName);
    final emailError = SteadfastValidators.validateEmail(email);
    final phoneError = SteadfastValidators.validatePhone(phone);
    final passwordError = SteadfastValidators.validatePassword(password);
    final matchError = password == confirmPassword
        ? null
        : 'Passwords do not match.';
    final termsError = acceptedTerms
        ? null
        : 'Please agree to the rules and terms first.';

    final firstError =
        nameError ??
        emailError ??
        phoneError ??
        passwordError ??
        matchError ??
        termsError;

    final checks = <String, String>{
      'Full Name': nameError == null ? 'Passed' : 'Failed',
      'Email Format': emailError == null ? 'Passed' : 'Failed',
      'Phone Format': phone.trim().isEmpty
          ? 'Skipped (optional)'
          : (phoneError == null ? 'Passed' : 'Failed'),
      'Password Strength': passwordError == null ? 'Passed' : 'Failed',
      'Confirm Match': matchError == null ? 'Passed' : 'Failed',
      'Terms Accepted': termsError == null ? 'Passed' : 'Failed',
      'Faith Tradition': faith.label,
    };

    if (firstError != null) {
      _recordEvent(
        stage: ValidationStage.signUp,
        status: ValidationStatus.failed,
        userEmail: email,
        title: 'Sign-Up Validation Failed',
        summary: firstError,
        details: checks,
        forceCloudLog: true,
      );
      notifyListeners();
      return firstError;
    }

    final normalizedEmail = email.trim().toLowerCase();

    if (SupabaseSync.isReady) {
      try {
        final response = await SupabaseSync.signUp(
          email: normalizedEmail,
          password: password,
          fullName: fullName.trim(),
          phone: phone.trim(),
          faith: faith.name,
        );

        if (response == null) {
          return 'Supabase is not initialized yet. Try Demo Session.';
        }

        if (response.session == null) {
          checks['Email Verification'] = 'Pending confirmation link';
          _recordEvent(
            stage: ValidationStage.signUp,
            status: ValidationStatus.warning,
            userEmail: normalizedEmail,
            title: 'Account Created (Awaiting Email Confirm)',
            summary: 'Verification link sent to $normalizedEmail.',
            details: checks,
            forceCloudLog: true,
          );
          notifyListeners();
          return 'Account created! Check your email to confirm your address before signing in.';
        }

        _isDemoMode = false;
        _isSignedIn = true;
        _userProfile = _userProfile.copyWith(
          fullName: fullName.trim(),
          email: normalizedEmail,
          phone: phone.trim(),
          faith: faith,
          isEmailVerified: response.user?.emailConfirmedAt != null,
        );
        checks['Backend'] = 'Supabase Auth';
        _recordEvent(
          stage: ValidationStage.signUp,
          status: ValidationStatus.passed,
          userEmail: normalizedEmail,
          title: 'Account Created & Signed In',
          summary: '${fullName.trim()} joined with ${faith.label}.',
          details: checks,
          forceCloudLog: true,
        );
        await hydrateFromSupabase();
        notifyListeners();
        return null;
      } on AuthException catch (e) {
        checks['Supabase Auth'] = 'Failed';
        _recordEvent(
          stage: ValidationStage.signUp,
          status: ValidationStatus.failed,
          userEmail: normalizedEmail,
          title: 'Sign-Up Rejected',
          summary: e.message,
          details: checks,
          forceCloudLog: true,
        );
        notifyListeners();
        return e.message;
      } catch (e) {
        final message =
            'Could not create account right now. Check connection and try again.';
        checks['Network Error'] = e.toString();
        _recordEvent(
          stage: ValidationStage.signUp,
          status: ValidationStatus.failed,
          userEmail: normalizedEmail,
          title: 'Sign-Up Error',
          summary: message,
          details: checks,
          forceCloudLog: true,
        );
        notifyListeners();
        return message;
      }
    }

    // Local fallback when Supabase is not configured.
    _demoCredentials[normalizedEmail] = password;
    _isDemoMode = true;
    _isSignedIn = true;
    _userProfile = _userProfile.copyWith(
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      faith: faith,
    );
    _recordEvent(
      stage: ValidationStage.signUp,
      status: ValidationStatus.passed,
      userEmail: normalizedEmail,
      title: 'Local Demo Account Created',
      summary: '${fullName.trim()} signed up in local demo mode.',
      details: checks,
    );
    notifyListeners();
    return null;
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final emailError = SteadfastValidators.validateEmail(email);
    final passwordEmpty = password.isEmpty ? 'Enter your password.' : null;
    final firstError = emailError ?? passwordEmpty;

    final checks = <String, String>{
      'Email Format': emailError == null ? 'Passed' : 'Failed',
      'Password Provided': passwordEmpty == null ? 'Passed' : 'Failed',
    };

    if (firstError != null) {
      _recordEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.failed,
        userEmail: email,
        title: 'Sign-In Validation Failed',
        summary: firstError,
        details: checks,
        forceCloudLog: true,
      );
      notifyListeners();
      return firstError;
    }

    final normalizedEmail = email.trim().toLowerCase();

    if (SupabaseSync.isReady) {
      try {
        final response = await SupabaseSync.signIn(
          email: normalizedEmail,
          password: password,
        );
        if (response == null || response.session == null) {
          return 'Sign-in did not return an active session.';
        }

        _isDemoMode = false;
        _isSignedIn = true;
        if (response.user != null) {
          _applyBasicAuthUser(response.user!);
        }
        checks['Backend'] = 'Supabase Auth';
        _recordEvent(
          stage: ValidationStage.signIn,
          status: ValidationStatus.passed,
          userEmail: normalizedEmail,
          title: 'Sign-In Successful',
          summary: 'Authenticated via Supabase Auth.',
          details: checks,
          forceCloudLog: true,
        );
        await hydrateFromSupabase();
        notifyListeners();
        return null;
      } on AuthException catch (e) {
        checks['Supabase Auth'] = 'Failed';
        _recordEvent(
          stage: ValidationStage.signIn,
          status: ValidationStatus.failed,
          userEmail: normalizedEmail,
          title: 'Sign-In Failed',
          summary: e.message,
          details: checks,
          forceCloudLog: true,
        );
        notifyListeners();
        return e.message;
      } catch (e) {
        const message =
            'Could not reach Supabase. Check your internet connection.';
        checks['Network Error'] = e.toString();
        _recordEvent(
          stage: ValidationStage.signIn,
          status: ValidationStatus.failed,
          userEmail: normalizedEmail,
          title: 'Sign-In Error',
          summary: message,
          details: checks,
          forceCloudLog: true,
        );
        notifyListeners();
        return message;
      }
    }

    // Local fallback when Supabase is not configured.
    final storedPass = _demoCredentials[normalizedEmail];
    if (storedPass != null && storedPass != password) {
      checks['Password Match'] = 'Failed';
      _recordEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.failed,
        userEmail: normalizedEmail,
        title: 'Sign-In Failed (Wrong Password)',
        summary: 'Incorrect password for local demo account.',
        details: checks,
      );
      notifyListeners();
      return 'Incorrect password.';
    }

    _isDemoMode = true;
    _isSignedIn = true;
    _userProfile = _userProfile.copyWith(email: normalizedEmail);
    _recordEvent(
      stage: ValidationStage.signIn,
      status: ValidationStatus.passed,
      userEmail: normalizedEmail,
      title: 'Local Demo Sign-In',
      summary: 'Signed in locally (offline demo mode).',
      details: checks,
    );
    notifyListeners();
    return null;
  }

  void enterDemoSession() {
    _clearSessionState();
    _isDemoMode = true;
    _isSignedIn = true;
    _userProfile = const UserProfile(
      fullName: 'Demo Explorer',
      email: 'demo@steadfast.local',
      phone: '',
      bio: 'Testing Steadfast locally before signing in with a real account.',
      goal: 'Explore Morning/Night check-ins, settings, and card validation.',
      faith: FaithTradition.christianity,
    );
    _recordEvent(
      stage: ValidationStage.signIn,
      status: ValidationStatus.info,
      userEmail: _userProfile.email,
      title: 'Entered Local Demo Session',
      summary: 'Demo mode runs in memory and does not modify Supabase.',
      details: {'Mode': 'In-memory Demo'},
    );
    notifyListeners();
  }

  void signOut() {
    final wasCloud = isCloudMode;
    final currentEmail = _userProfile.email;

    if (wasCloud) {
      // Log before clearing the session so auth.uid() matches user_id under RLS.
      unawaited(
        SupabaseSync.logValidationEvent(
          userEmail: currentEmail,
          stage: ValidationStage.signOut.dbValue,
          status: ValidationStatus.info.dbValue,
          title: 'User Signed Out',
          summary: 'Signed out cleanly from Steadfast.',
          details: {'Backend': 'Supabase Auth'},
        ).whenComplete(() => SupabaseSync.signOut()),
      );
    }

    _clearSessionState();
    if (!wasCloud) {
      _recordEvent(
        stage: ValidationStage.signOut,
        status: ValidationStatus.info,
        userEmail: currentEmail,
        title: 'Exited Demo Session',
        summary: 'Returned to Sign In / Sign Up screen.',
        details: {'Mode': 'In-memory Demo'},
      );
    }
    notifyListeners();
  }

  // ── Profile & Settings ─────────────────────────────────────────────────────

  String? updateProfile({
    required String fullName,
    required String email,
    required String phone,
    required String bio,
    required String goal,
    required FaithTradition faith,
  }) {
    final nameError = SteadfastValidators.validateFullName(fullName);
    final emailError = SteadfastValidators.validateEmail(email);
    final phoneError = SteadfastValidators.validatePhone(phone);
    final firstError = nameError ?? emailError ?? phoneError;

    final checks = <String, String>{
      'Full Name': nameError == null ? 'Passed' : 'Failed',
      'Email Format': emailError == null ? 'Passed' : 'Failed',
      'Phone Format': phone.trim().isEmpty
          ? 'Skipped (optional)'
          : (phoneError == null ? 'Passed' : 'Failed'),
      'Faith Tradition': faith.label,
    };

    if (firstError != null) {
      _recordEvent(
        stage: ValidationStage.profileEdit,
        status: ValidationStatus.failed,
        userEmail: _userProfile.email,
        title: 'Profile Update Rejected',
        summary: firstError,
        details: checks,
      );
      notifyListeners();
      return firstError;
    }

    _userProfile = _userProfile.copyWith(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      bio: bio.trim(),
      goal: goal.trim(),
      faith: faith,
    );

    if (isCloudMode) {
      unawaited(
        SupabaseSync.updateProfile(
          fullName: _userProfile.fullName,
          email: _userProfile.email,
          phone: _userProfile.phone,
          bio: _userProfile.bio,
          goal: _userProfile.goal,
          faith: _userProfile.faith.name,
        ),
      );
    }

    _recordEvent(
      stage: ValidationStage.profileEdit,
      status: ValidationStatus.passed,
      userEmail: _userProfile.email,
      title: 'Profile Updated',
      summary: 'Saved details for ${_userProfile.fullName}.',
      details: checks,
    );
    notifyListeners();
    return null;
  }

  void updateFaith(FaithTradition faith) {
    if (_userProfile.faith == faith) return;
    _userProfile = _userProfile.copyWith(faith: faith);

    if (isCloudMode) {
      unawaited(SupabaseSync.updateProfile(faith: faith.name));
    }

    _recordEvent(
      stage: ValidationStage.profileEdit,
      status: ValidationStatus.info,
      userEmail: _userProfile.email,
      title: 'Faith Tradition Changed',
      summary: 'Updated to ${faith.label}.',
      details: {'Faith Tradition': faith.label},
    );
    notifyListeners();
  }

  void updateSettings(AppSettings updated, {required String changeNote}) {
    _settings = updated;

    NotificationService.instance.syncSchedules(
      enabled: updated.pushNotifications,
      morningReminder: updated.morningReminder,
      nightReminder: updated.nightReminder,
    );

    if (isCloudMode) {
      unawaited(
        SupabaseSync.upsertSettings(
          pushNotifications: updated.pushNotifications,
          morningReminderHour: updated.morningReminder.hour,
          morningReminderMinute: updated.morningReminder.minute,
          nightReminderHour: updated.nightReminder.hour,
          nightReminderMinute: updated.nightReminder.minute,
          soundAndHaptics: updated.soundAndHaptics,
          showDailyQuote: updated.showDailyQuote,
          privacyBlurEnabled: updated.privacyBlurEnabled,
          requireAppPin: updated.requireAppPin,
        ),
      );
    }

    _recordEvent(
      stage: ValidationStage.settings,
      status: ValidationStatus.info,
      userEmail: _userProfile.email,
      title: 'Setting Updated',
      summary: changeNote,
      details: {'Change': changeNote},
    );
    notifyListeners();
  }

  void updateReminderTime(CheckInPeriod period, TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    final updated = period == CheckInPeriod.morning
        ? _settings.copyWith(morningReminder: time)
        : _settings.copyWith(nightReminder: time);
    updateSettings(
      updated,
      changeNote: '${period.label} reminder set to $hh:$mm',
    );
  }

  // ── Check-Ins & Surveys ────────────────────────────────────────────────────

  DayOutcome submitCheckIn({
    required CheckInPeriod period,
    required MoodOption mood,
    required bool stayedClean,
    required int urgeLevel,
    required List<String> triggers,
    required String note,
  }) {
    final entry = CheckInEntry(
      id: _nextLocalId('ci'),
      dayNumber: _currentDay,
      period: period,
      mood: mood,
      stayedClean: stayedClean,
      urgeLevel: urgeLevel,
      triggers: List.unmodifiable(triggers),
      note: note.trim(),
      timestamp: DateTime.now(),
    );

    _entries.insert(0, entry);
    _consecutiveMissedDays = 0;

    if (period == CheckInPeriod.morning && !nightDone) {
      _nightUnlockDuration = _defaultNightCooldown;
      _nightUnlockAt = DateTime.now().add(_defaultNightCooldown);
      _syncCountdownTimer();
    } else if (period == CheckInPeriod.night) {
      _nightUnlockAt = null;
      _syncCountdownTimer();
      if (stayedClean) {
        _streakDays += 1;
      } else {
        _streakDays = 0;
      }
    }

    if (isCloudMode) {
      unawaited(
        SupabaseSync.insertCheckIn(
          dayNumber: entry.dayNumber,
          period: entry.period.dbValue,
          mood: entry.mood.label,
          stayedClean: entry.stayedClean,
          urgeLevel: entry.urgeLevel,
          triggers: entry.triggers,
          note: entry.note,
        ),
      );
      unawaited(
        SupabaseSync.updateProfile(
          streakDays: _streakDays,
          consecutiveMissedDays: _consecutiveMissedDays,
          nightUnlockAt: _nightUnlockAt,
          clearNightUnlockAt: _nightUnlockAt == null,
        ),
      );
    }

    _recordEvent(
      stage: ValidationStage.survey,
      status: stayedClean ? ValidationStatus.passed : ValidationStatus.warning,
      userEmail: _userProfile.email,
      title: 'Day $_currentDay · ${period.label}',
      summary:
          'Mood: ${mood.label} · Urge: $urgeLevel/5 · ${stayedClean ? 'Clean' : 'Slipped'}',
      details: {
        'Day': '$_currentDay',
        'Period': period.label,
        'Mood': mood.label,
        'Stayed Clean': stayedClean ? 'Yes' : 'No',
        'Urge Level': '$urgeLevel / 5',
        'Triggers': triggers.isEmpty ? 'None' : triggers.join(', '),
      },
    );

    notifyListeners();
    return todayOutcome;
  }

  void submitMissedSurvey({required String reason, required String note}) {
    final survey = MissedDaySurvey(
      id: _nextLocalId('ms'),
      dayNumber: _currentDay,
      reason: reason.trim(),
      note: note.trim(),
      timestamp: DateTime.now(),
    );
    _missedSurveys.insert(0, survey);

    if (isCloudMode) {
      unawaited(
        SupabaseSync.insertMissedSurvey(
          dayNumber: survey.dayNumber,
          reason: survey.reason,
          note: survey.note,
        ),
      );
    }

    _recordEvent(
      stage: ValidationStage.missedSurvey,
      status: ValidationStatus.warning,
      userEmail: _userProfile.email,
      title: 'Day $_currentDay · Missed-Day Survey',
      summary: 'Barrier: ${survey.reason}',
      details: {
        'Day': '$_currentDay',
        'Barrier Reason': survey.reason,
        'Note Added': survey.note.isEmpty ? 'No' : 'Yes',
      },
    );
    notifyListeners();
  }

  // ── Payment Cards (Tokenized Metadata Only) ────────────────────────────────

  CardValidationResult addCardWithValidation({
    required String cardholderName,
    required String cardNumber,
    required String expiry,
    required String cvv,
    required String billingEmail,
    required bool setAsDefault,
  }) {
    final digits = SteadfastValidators.digitsOnly(cardNumber);
    final brand = SteadfastValidators.detectCardBrand(digits);
    final last4 = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : '----';

    final nameError = SteadfastValidators.validateFullName(cardholderName);
    final luhnOk = SteadfastValidators.passesLuhnCheck(digits);
    final expiryParsed = SteadfastValidators.parseExpiry(expiry);
    final expiryOk = SteadfastValidators.isValidExpiry(expiry);
    final cvvOk = SteadfastValidators.isValidCvv(cvv, brand: brand);
    final emailError = SteadfastValidators.validateEmail(billingEmail);

    final checks = <String, String>{
      'Cardholder Name': nameError == null ? 'Passed' : 'Failed',
      'Card Brand': brand,
      'Masked Ending': '•••• $last4',
      'Luhn Check': luhnOk ? 'Passed' : 'Failed',
      'Expiry Date': expiryOk ? 'Passed' : 'Failed',
      'CVV Format': cvvOk ? 'Passed' : 'Failed',
      'Billing Email': emailError == null ? 'Passed' : 'Failed',
    };

    String? errorMessage;
    if (nameError != null) {
      errorMessage = nameError;
    } else if (!luhnOk) {
      errorMessage = 'Enter a valid card number that passes the Luhn check.';
    } else if (!expiryOk || expiryParsed == null) {
      errorMessage = 'Enter a valid future expiry date (MM/YY).';
    } else if (!cvvOk) {
      final expected = brand == 'American Express' ? 4 : 3;
      errorMessage = 'Enter a valid $expected-digit CVV code.';
    } else if (emailError != null) {
      errorMessage = emailError;
    }

    if (errorMessage != null) {
      _recordEvent(
        stage: ValidationStage.paymentCard,
        status: ValidationStatus.failed,
        userEmail: _userProfile.email,
        title: 'Card Validation Failed ($brand)',
        summary: errorMessage,
        details: checks,
      );
      notifyListeners();
      return CardValidationResult(success: false, message: errorMessage);
    }

    final (month, year) = expiryParsed!;
    final shouldBeDefault = setAsDefault || _savedCards.isEmpty;
    if (shouldBeDefault) {
      for (var i = 0; i < _savedCards.length; i++) {
        _savedCards[i] = _savedCards[i].copyWith(isDefault: false);
      }
    }

    final tempId = _nextLocalId('card');
    final tokenRef = _makeDemoToken();
    const statusLabel = 'Validated (Simulated Token)';

    final record = PaymentCardRecord(
      id: tempId,
      cardholderName: cardholderName.trim(),
      brand: brand,
      last4: last4,
      expiryMonth: month,
      expiryYear: year,
      billingEmail: billingEmail.trim().toLowerCase(),
      isDefault: shouldBeDefault,
      verificationStatus: statusLabel,
      processorRef: tokenRef,
    );

    _savedCards.insert(0, record);
    checks['Token Ref'] = tokenRef;

    if (isCloudMode) {
      final futureId = SupabaseSync.insertPaymentMethod(
        cardholderName: record.cardholderName,
        brand: record.brand,
        last4: record.last4,
        expiryMonth: record.expiryMonth,
        expiryYear: record.expiryYear,
        billingEmail: record.billingEmail,
        isDefault: record.isDefault,
        verificationStatus: record.verificationStatus,
        processorRef: record.processorRef,
      );
      _pendingCardIds[tempId] = futureId;
      unawaited(
        futureId.then((realId) {
          _pendingCardIds.remove(tempId);
          if (realId == null) return;
          final idx = _savedCards.indexWhere((c) => c.id == tempId);
          if (idx != -1) {
            _savedCards[idx] = _savedCards[idx].copyWith(id: realId);
            notifyListeners();
          }
        }),
      );
    }

    _recordEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.passed,
      userEmail: _userProfile.email,
      title: 'Card Validated ($brand •••• $last4)',
      summary: 'Saved masked metadata only (no full number or CVV stored).',
      details: checks,
    );
    notifyListeners();
    return CardValidationResult(
      success: true,
      message: 'Saved $brand •••• $last4 cleanly.',
    );
  }

  void setDefaultCard(String cardId) {
    final idx = _savedCards.indexWhere((c) => c.id == cardId);
    if (idx == -1) return;
    final selected = _savedCards[idx];
    for (var i = 0; i < _savedCards.length; i++) {
      _savedCards[i] = _savedCards[i].copyWith(isDefault: i == idx);
    }

    if (isCloudMode) {
      final pending = _pendingCardIds[cardId];
      if (pending != null) {
        unawaited(
          pending.then((realId) {
            if (realId != null) {
              unawaited(SupabaseSync.setDefaultPaymentMethod(realId));
            }
          }),
        );
      } else {
        unawaited(SupabaseSync.setDefaultPaymentMethod(cardId));
      }
    }

    _recordEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.info,
      userEmail: _userProfile.email,
      title: 'Default Card Changed',
      summary: '${selected.brand} •••• ${selected.last4} is now default.',
      details: {'Card': '${selected.brand} •••• ${selected.last4}'},
    );
    notifyListeners();
  }

  void removeCard(String cardId) {
    final idx = _savedCards.indexWhere((c) => c.id == cardId);
    if (idx == -1) return;
    final removed = _savedCards.removeAt(idx);
    if (removed.isDefault && _savedCards.isNotEmpty) {
      _savedCards[0] = _savedCards[0].copyWith(isDefault: true);
    }

    if (isCloudMode) {
      final pending = _pendingCardIds[cardId];
      if (pending != null) {
        unawaited(
          pending.then((realId) {
            if (realId != null) {
              unawaited(SupabaseSync.deletePaymentMethod(realId));
            }
          }),
        );
      } else {
        unawaited(SupabaseSync.deletePaymentMethod(cardId));
      }
    }

    _recordEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.info,
      userEmail: _userProfile.email,
      title: 'Card Removed',
      summary: 'Removed ${removed.brand} •••• ${removed.last4}.',
      details: {'Card': '${removed.brand} •••• ${removed.last4}'},
    );
    notifyListeners();
  }

  // ── Quotes, Admin Logs & Demo Controls ─────────────────────────────────────

  void nextQuote() {
    _quoteIndex = (_quoteIndex + 1) % _quotes.length;
    notifyListeners();
  }

  void clearValidationLogs() {
    _validationEvents.clear();
    if (isCloudMode && _isAdmin) {
      unawaited(SupabaseSync.clearValidationEvents());
    }
    notifyListeners();
  }

  void startTenSecondTestCountdown() {
    if (nightDone) return;
    _nightUnlockDuration = const Duration(seconds: 10);
    _nightUnlockAt = DateTime.now().add(const Duration(seconds: 10));
    if (isCloudMode) {
      unawaited(SupabaseSync.updateProfile(nightUnlockAt: _nightUnlockAt));
    }
    _syncCountdownTimer();
    notifyListeners();
  }

  void unlockNightNowForDemo() {
    if (nightDone) return;
    _nightUnlockAt = null;
    if (isCloudMode) {
      unawaited(SupabaseSync.updateProfile(clearNightUnlockAt: true));
    }
    _syncCountdownTimer();
    notifyListeners();
  }

  void simulateNextDay() {
    if (completedTodayCount == 0) {
      _consecutiveMissedDays = math.min(
        maxConsecutiveMissedDays,
        _consecutiveMissedDays + 1,
      );
      if (_consecutiveMissedDays >= maxConsecutiveMissedDays) {
        _isAccountLocked = true;
      }
    }
    _currentDay = math.min(totalCommitmentDays, _currentDay + 1);
    _nightUnlockAt = null;
    _syncCountdownTimer();

    if (isCloudMode) {
      unawaited(
        SupabaseSync.updateProfile(
          currentDay: _currentDay,
          consecutiveMissedDays: _consecutiveMissedDays,
          isAccountLocked: _isAccountLocked,
          clearNightUnlockAt: true,
        ),
      );
    }
    notifyListeners();
  }

  void triggerDemoLockout() {
    _consecutiveMissedDays = maxConsecutiveMissedDays;
    _isAccountLocked = true;
    _countdownTimer?.cancel();
    _countdownTimer = null;

    if (isCloudMode) {
      unawaited(
        SupabaseSync.updateProfile(
          consecutiveMissedDays: _consecutiveMissedDays,
          isAccountLocked: true,
        ),
      );
    }
    notifyListeners();
  }

  void resetDemoAccount() {
    _consecutiveMissedDays = 0;
    _isAccountLocked = false;
    if (isCloudMode) {
      unawaited(
        SupabaseSync.updateProfile(
          consecutiveMissedDays: 0,
          isAccountLocked: false,
        ),
      );
    }
    notifyListeners();
  }

  Future<String?> sendPasswordReset(String email) async {
    final emailError = SteadfastValidators.validateEmail(email);
    if (emailError != null) return emailError;

    final normalizedEmail = email.trim().toLowerCase();
    if (!SupabaseSync.isReady) {
      return 'Supabase is not initialized yet.';
    }

    try {
      await SupabaseSync.resetPasswordForEmail(normalizedEmail);
      _recordEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.info,
        userEmail: normalizedEmail,
        title: 'Password Reset Requested',
        summary: 'Sent recovery link to $normalizedEmail.',
        details: {'Backend': 'Supabase Auth'},
        forceCloudLog: true,
      );
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not send reset email right now. Check your connection.';
    }
  }

  Future<String?> completePasswordReset({
    required String newPassword,
    required String confirmPassword,
  }) async {
    final passwordError = SteadfastValidators.validatePassword(newPassword);
    final matchError = newPassword == confirmPassword
        ? null
        : 'Passwords do not match.';
    final firstError = passwordError ?? matchError;
    if (firstError != null) return firstError;

    try {
      await SupabaseSync.updatePassword(newPassword);
      _isPasswordRecovery = false;
      _recordEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.passed,
        userEmail: _userProfile.email,
        title: 'Password Updated',
        summary: 'Password reset completed via recovery link.',
        details: {'Backend': 'Supabase Auth'},
      );
      await hydrateFromSupabase();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not update password right now. Try again.';
    }
  }

  Future<String?> signInWithGoogle() async {
    if (!SupabaseSync.isReady) {
      return 'Supabase is not initialized yet.';
    }
    try {
      final launched = await SupabaseSync.signInWithGoogle();
      if (!launched) {
        return 'Could not open Google Sign-In. Please try again.';
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Google Sign-In failed to launch. Check your connection.';
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
