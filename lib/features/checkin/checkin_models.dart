import 'dart:async';

import 'package:material_ui/material_ui.dart';

enum CheckInPeriod {
  morning(
    'Morning Check-In',
    'Start grounded & set intent',
    Icons.wb_sunny_rounded,
  ),
  night(
    'Night Check-In',
    'Reflect & close your day strong',
    Icons.nightlight_round,
  );

  const CheckInPeriod(this.label, this.subtitle, this.icon);
  final String label;
  final String subtitle;
  final IconData icon;
}

enum DayOutcome { complete, partial, missed }

enum MoodOption {
  great('Strong', Icons.sentiment_very_satisfied_rounded, Color(0xFF34D399)),
  steady('Steady', Icons.sentiment_satisfied_rounded, Color(0xFF10B981)),
  neutral('Okay', Icons.sentiment_neutral_rounded, Color(0xFFF59E0B)),
  uneasy('Restless', Icons.sentiment_dissatisfied_rounded, Color(0xFFFB7185)),
  heavy('Heavy', Icons.cloud_outlined, Color(0xFF94A3B8));

  const MoodOption(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

enum FaithTradition {
  christianity(
    'Christianity',
    'Grace, renewal, and daily strength.',
    'Strength grows in honest surrender—take this hour faithfully, one step at a time.',
  ),
  islam(
    'Islam',
    'Patience (sabr), intention, and mercy.',
    'Every small restraint done with sincerity builds lasting discipline and peace of heart.',
  ),
  judaism(
    'Judaism',
    'Teshuvah, reflection, and renewal.',
    'Returning to the right path is always open today. Guard your attention and honor your progress.',
  ),
  hinduism(
    'Hinduism',
    'Self-mastery, clarity, and steady mind.',
    'Calm the restless mind through steady practice—your choices today shape tomorrow’s clarity.',
  ),
  buddhism(
    'Buddhism',
    'Mindfulness, non-attachment, compassion.',
    'Observe the urge like a passing cloud without chasing it. Breathe, notice, and let it pass.',
  ),
  sikhism(
    'Sikhism',
    'Courage, humility, and inner focus.',
    'Walk forward with steady remembrance and honest discipline—each check-in protects your peace.',
  ),
  traditional(
    'Traditional / Ancestral',
    'Wisdom, honor, and community grounding.',
    'Stand firm in who you are becoming—your daily discipline honors both yourself and those ahead.',
  ),
  mindfulness(
    'Spiritual / Mindfulness',
    'Purpose, presence, and calm awareness.',
    'You are not your impulses. Pause for three breaths, observe the feeling, and choose wisely.',
  );

  const FaithTradition(this.label, this.subtitle, this.dailyReflection);
  final String label;
  final String subtitle;
  final String dailyReflection;
}

enum ValidationStage {
  signUp('Sign Up', Icons.person_add_alt_1_rounded),
  signIn('Sign In', Icons.login_rounded),
  signOut('Sign Out', Icons.logout_rounded),
  profileEdit('Profile Edit', Icons.manage_accounts_rounded),
  settings('App Settings', Icons.settings_rounded),
  survey('Check-In Survey', Icons.assignment_turned_in_rounded),
  missedSurvey('Missed Survey', Icons.cloud_outlined),
  paymentCard('Payment Card', Icons.credit_card_rounded);

  const ValidationStage(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum ValidationStatus {
  passed('Validated', Color(0xFF34D399)),
  warning('Warning', Color(0xFFF59E0B)),
  failed('Failed', Color(0xFFF43F5E)),
  info('Updated', Color(0xFF38BDF8));

  const ValidationStatus(this.label, this.color);
  final String label;
  final Color color;
}

class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.bio,
    required this.goal,
    required this.faith,
    required this.createdAt,
    required this.isEmailVerified,
  });

  final String fullName;
  final String email;
  final String phone;
  final String bio;
  final String goal;
  final FaithTradition faith;
  final DateTime createdAt;
  final bool isEmailVerified;

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? bio,
    String? goal,
    FaithTradition? faith,
    DateTime? createdAt,
    bool? isEmailVerified,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
      goal: goal ?? this.goal,
      faith: faith ?? this.faith,
      createdAt: createdAt ?? this.createdAt,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }
}

class AppSettings {
  const AppSettings({
    required this.pushNotifications,
    required this.morningReminder,
    required this.nightReminder,
    required this.soundAndHaptics,
    required this.showDailyQuote,
    required this.privacyBlurEnabled,
    required this.requireAppPin,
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
    required this.addedAt,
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
  final DateTime addedAt;

  String get formattedExpiry {
    final mm = expiryMonth.toString().padLeft(2, '0');
    final yy = (expiryYear % 100).toString().padLeft(2, '0');
    return '$mm/$yy';
  }

  PaymentCardRecord copyWith({bool? isDefault}) {
    return PaymentCardRecord(
      id: id,
      cardholderName: cardholderName,
      brand: brand,
      last4: last4,
      expiryMonth: expiryMonth,
      expiryYear: expiryYear,
      billingEmail: billingEmail,
      isDefault: isDefault ?? this.isDefault,
      verificationStatus: verificationStatus,
      processorRef: processorRef,
      addedAt: addedAt,
    );
  }
}

class ValidationEvent {
  const ValidationEvent({
    required this.id,
    required this.stage,
    required this.status,
    required this.title,
    required this.summary,
    required this.userEmail,
    required this.timestamp,
    required this.details,
  });

  final String id;
  final ValidationStage stage;
  final ValidationStatus status;
  final String title;
  final String summary;
  final String userEmail;
  final DateTime timestamp;
  final Map<String, String> details;
}

class CardValidationResult {
  const CardValidationResult({
    required this.success,
    required this.message,
    this.card,
  });

  final bool success;
  final String message;
  final PaymentCardRecord? card;
}

class SteadfastValidators {
  const SteadfastValidators._();

  static String digitsOnly(String input) => input.replaceAll(RegExp(r'\D'), '');

  static String? validateFullName(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      return 'Enter your full name (at least 2 characters).';
    }
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
    if (!emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'\d').hasMatch(value);
    if (!hasLetter || !hasDigit) {
      return 'Password must include both letters and numbers.';
    }
    return null;
  }

  static String? validatePhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final digits = digitsOnly(trimmed);
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number (7–15 digits) or leave blank.';
    }
    return null;
  }

  static String detectCardBrand(String rawNumber) {
    final digits = digitsOnly(rawNumber);
    if (digits.startsWith('4')) return 'Visa';
    if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(digits)) return 'Mastercard';
    if (RegExp(r'^3[47]').hasMatch(digits)) return 'American Express';
    if (RegExp(r'^(506|6500|5078)').hasMatch(digits)) return 'Verve';
    if (digits.startsWith('6')) return 'Discover';
    return 'Card';
  }

  static bool passesLuhnCheck(String rawNumber) {
    final digits = digitsOnly(rawNumber);
    if (digits.length < 13 || digits.length > 19) return false;
    var sum = 0;
    var alternate = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = digits.codeUnitAt(i) - 48;
      if (n < 0 || n > 9) return false;
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  static ({int month, int year})? parseExpiry(String input) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(input.trim());
    if (match == null) return null;
    final month = int.tryParse(match.group(1)!);
    final shortYear = int.tryParse(match.group(2)!);
    if (month == null || shortYear == null) return null;
    if (month < 1 || month > 12) return null;
    return (month: month, year: 2000 + shortYear);
  }

  static bool isValidExpiry(String input) {
    final parsed = parseExpiry(input);
    if (parsed == null) return false;
    final now = DateTime.now();
    if (parsed.year < now.year) return false;
    if (parsed.year == now.year && parsed.month < now.month) return false;
    return true;
  }

  static bool isValidCvv(String rawCvv, {required String brand}) {
    final digits = digitsOnly(rawCvv);
    if (brand == 'American Express') return digits.length == 4;
    return digits.length == 3;
  }
}

class CheckInEntry {
  const CheckInEntry({
    required this.id,
    required this.dayNumber,
    required this.timestamp,
    required this.period,
    required this.mood,
    required this.stayedClean,
    required this.urgeLevel,
    required this.triggers,
    required this.note,
  });

  final String id;
  final int dayNumber;
  final DateTime timestamp;
  final CheckInPeriod period;
  final MoodOption mood;
  final bool stayedClean;
  final int urgeLevel;
  final List<String> triggers;
  final String note;
}

class MissedDaySurvey {
  const MissedDaySurvey({
    required this.id,
    required this.dayNumber,
    required this.timestamp,
    required this.reason,
    required this.note,
  });

  final String id;
  final int dayNumber;
  final DateTime timestamp;
  final String reason;
  final String note;
}

class QuoteItem {
  const QuoteItem({
    required this.text,
    required this.author,
    required this.tag,
  });

  final String text;
  final String author;
  final String tag;
}

class BookItem {
  const BookItem({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.isPaid,
    required this.priceLabel,
    required this.isOwned,
    required this.chapterLabel,
    required this.progress,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final bool isPaid;
  final String priceLabel;
  final bool isOwned;
  final String chapterLabel;
  final double progress;
}

class SteadfastStore extends ChangeNotifier {
  static const int totalCommitmentDays = 30;
  static const int maxConsecutiveMissedDays = 10;
  static const Duration defaultEveningCooldown = Duration(hours: 12);

  static const List<String> availableTriggers = [
    'Stress',
    'Boredom',
    'Late night',
    'Social cue',
    'Loneliness',
    'Fatigue',
  ];

  static const List<String> missedReasons = [
    'I forgot to check in',
    'My day got too busy',
    'Feeling overwhelmed',
    'I slipped and felt discouraged',
    'Device or battery issue',
  ];

  static const List<QuoteItem> quotes = [
    QuoteItem(
      text: 'Discipline is choosing between what you want now and what you want most.',
      author: 'Abraham Lincoln',
      tag: 'SELF-CONTROL',
    ),
    QuoteItem(
      text: 'You do not need to win the whole year today—just win this morning and tonight.',
      author: 'Steadfast Daily',
      tag: 'COMMITMENT',
    ),
    QuoteItem(
      text: 'Small honest moments repeated daily build unshakeable strength.',
      author: 'Steadfast Daily',
      tag: 'HABIT',
    ),
    QuoteItem(
      text: 'Between stimulus and response there is a space. In that space lies your freedom.',
      author: 'Viktor Frankl',
      tag: 'AWARENESS',
    ),
    QuoteItem(
      text: 'An urge feels loud for ten minutes, then fades. Protect those ten minutes.',
      author: 'Recovery Principle',
      tag: 'URGE SURFING',
    ),
  ];

  static const List<BookItem> catalogBooks = [
    BookItem(
      id: 'b1',
      title: 'Quiet the Storm Within',
      author: 'E. Mercer',
      category: 'Mindset',
      isPaid: false,
      priceLabel: 'Free',
      isOwned: true,
      chapterLabel: 'Chapter 3 · Page 42',
      progress: 0.42,
    ),
    BookItem(
      id: 'b2',
      title: 'Thirty Mornings of Mastery',
      author: 'D. Okafor',
      category: 'Discipline',
      isPaid: true,
      priceLabel: r'$4.99',
      isOwned: true,
      chapterLabel: 'Chapter 5 · Page 88',
      progress: 0.64,
    ),
    BookItem(
      id: 'b3',
      title: 'Breaking the Loop',
      author: 'Dr. S. Patel',
      category: 'Recovery',
      isPaid: true,
      priceLabel: r'$6.99',
      isOwned: false,
      chapterLabel: 'Not started',
      progress: 0.0,
    ),
    BookItem(
      id: 'b4',
      title: 'Stillness Before Sleep',
      author: 'M. Holloway',
      category: 'Evening',
      isPaid: false,
      priceLabel: 'Free',
      isOwned: true,
      chapterLabel: 'Chapter 1 · Page 9',
      progress: 0.12,
    ),
  ];

  // --- Session, profile, settings, cards, and validation logs ---
  // Milestone 1 stores these in memory only; Milestone 2 moves them to Supabase.
  bool isSignedIn = false;
  final Map<String, String> _demoCredentials = {};

  UserProfile userProfile = UserProfile(
    fullName: 'Steadfast Member',
    email: 'demo@steadfast.app',
    phone: '',
    bio: 'Building daily discipline one morning and night at a time.',
    goal: 'Complete my first 30 days clean and consistent.',
    faith: FaithTradition.christianity,
    createdAt: DateTime.now(),
    isEmailVerified: false,
  );

  AppSettings settings = const AppSettings(
    pushNotifications: true,
    morningReminder: TimeOfDay(hour: 7, minute: 0),
    nightReminder: TimeOfDay(hour: 21, minute: 30),
    soundAndHaptics: true,
    showDailyQuote: true,
    privacyBlurEnabled: false,
    requireAppPin: false,
  );

  final List<PaymentCardRecord> savedCards = [];
  final List<ValidationEvent> validationEvents = [];

  // --- Core 30-day check-in state ---
  int currentDay = 1;
  int streakDays = 0;
  int consecutiveMissedDays = 0;
  int _quoteIndex = 0;

  bool morningDone = false;
  bool nightDone = false;
  bool _countedFullDayToday = false;

  Duration eveningCooldown = defaultEveningCooldown;
  Duration _activeCooldownTotal = defaultEveningCooldown;
  DateTime? nightUnlockAt;
  Timer? _countdownTimer;

  final List<CheckInEntry> entries = [];
  final List<MissedDaySurvey> missedSurveys = [];

  // --- Backward-compatible getters ---
  FaithTradition get faith => userProfile.faith;
  TimeOfDay get morningReminder => settings.morningReminder;
  TimeOfDay get nightReminder => settings.nightReminder;

  QuoteItem get activeQuote => quotes[_quoteIndex % quotes.length];
  bool get isAccountLocked => consecutiveMissedDays >= maxConsecutiveMissedDays;
  int get completedTodayCount => (morningDone ? 1 : 0) + (nightDone ? 1 : 0);

  List<BookItem> get purchasedVaultBooks =>
      catalogBooks.where((b) => b.isPaid && b.isOwned).toList();

  BookItem get activeReadingBook => catalogBooks.first;

  int get failedValidationCount =>
      validationEvents.where((e) => e.status == ValidationStatus.failed).length;

  int get passedValidationCount =>
      validationEvents.where((e) => e.status == ValidationStatus.passed).length;

  int get totalSurveyResponses => entries.length + missedSurveys.length;

  DayOutcome get todayOutcome {
    if (morningDone && nightDone) return DayOutcome.complete;
    if (morningDone || nightDone) return DayOutcome.partial;
    return DayOutcome.missed;
  }

  Duration get nightTimeRemaining {
    final unlockAt = nightUnlockAt;
    if (!morningDone || nightDone || unlockAt == null) return Duration.zero;
    final diff = unlockAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  bool get isNightWaitingOnMorning => !morningDone && !nightDone;

  bool get isNightWaitingOnCountdown =>
      morningDone && !nightDone && nightTimeRemaining > Duration.zero;

  bool get isNightUnlocked =>
      morningDone && !nightDone && nightTimeRemaining <= Duration.zero;

  String get formattedNightCountdown {
    final remaining = nightTimeRemaining;
    if (remaining <= Duration.zero) return '00:00:00';
    final hours = remaining.inHours.toString().padLeft(2, '0');
    final minutes = (remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  double get nightUnlockProgress {
    if (!morningDone) return 0.0;
    if (isNightUnlocked || nightDone) return 1.0;
    final totalMs = _activeCooldownTotal.inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final remainingMs = nightTimeRemaining.inMilliseconds.clamp(0, totalMs);
    return (1.0 - (remainingMs / totalMs)).clamp(0.0, 1.0);
  }

  bool canCheckIn(CheckInPeriod period) {
    if (isAccountLocked) return false;
    if (period == CheckInPeriod.morning) return !morningDone;
    return isNightUnlocked;
  }

  bool isCompleted(CheckInPeriod period) =>
      period == CheckInPeriod.morning ? morningDone : nightDone;

  void _logEvent({
    required ValidationStage stage,
    required ValidationStatus status,
    required String title,
    required String summary,
    required Map<String, String> details,
    String? emailOverride,
  }) {
    validationEvents.insert(
      0,
      ValidationEvent(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        stage: stage,
        status: status,
        title: title,
        summary: summary,
        userEmail: emailOverride ?? userProfile.email,
        timestamp: DateTime.now(),
        details: Map.unmodifiable(details),
      ),
    );
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $suffix';
  }

  // --- Auth actions ---
  String? signUp({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required FaithTradition faith,
    required bool acceptedTerms,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final nameErr = SteadfastValidators.validateFullName(fullName);
    final emailErr = SteadfastValidators.validateEmail(normalizedEmail);
    final passErr = SteadfastValidators.validatePassword(password);
    final phoneErr = SteadfastValidators.validatePhone(phone);
    final matchErr = password == confirmPassword
        ? null
        : 'Passwords do not match.';
    final termsErr = acceptedTerms
        ? null
        : 'Please accept the terms to continue.';
    final dupErr = _demoCredentials.containsKey(normalizedEmail)
        ? 'An account with this email already exists.'
        : null;

    final firstError =
        nameErr ??
        emailErr ??
        dupErr ??
        phoneErr ??
        passErr ??
        matchErr ??
        termsErr;

    if (firstError != null) {
      _logEvent(
        stage: ValidationStage.signUp,
        status: ValidationStatus.failed,
        title: 'Sign-up validation failed',
        summary: firstError,
        emailOverride: normalizedEmail.isEmpty ? 'unknown' : normalizedEmail,
        details: {
          'Name Check': nameErr == null ? 'Passed' : 'Failed',
          'Email Check': emailErr == null && dupErr == null
              ? 'Passed'
              : (dupErr ?? 'Failed'),
          'Phone Check': phone.trim().isEmpty
              ? 'Optional (blank)'
              : (phoneErr == null ? 'Passed' : 'Failed'),
          'Password Check': passErr == null
              ? 'Passed (${password.length} chars)'
              : 'Failed',
          'Confirm Match': matchErr == null ? 'Passed' : 'Failed',
          'Terms Accepted': acceptedTerms ? 'Yes' : 'No',
          'Raw Password': 'Never stored',
        },
      );
      notifyListeners();
      return firstError;
    }

    _demoCredentials[normalizedEmail] = password;
    userProfile = UserProfile(
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      bio: 'Building daily discipline one morning and night at a time.',
      goal: 'Complete my first 30 days clean and consistent.',
      faith: faith,
      createdAt: DateTime.now(),
      isEmailVerified: true,
    );
    isSignedIn = true;

    _logEvent(
      stage: ValidationStage.signUp,
      status: ValidationStatus.passed,
      title: 'New account created',
      summary: '${userProfile.fullName} signed up and passed all checks.',
      details: {
        'Full Name': userProfile.fullName,
        'Email': normalizedEmail,
        'Phone': phone.trim().isEmpty ? 'Not provided' : phone.trim(),
        'Faith Tradition': faith.label,
        'Password Strength':
            'Passed (${password.length} chars, letters + numbers)',
        'Terms Accepted': 'Yes',
        'Email Status': 'Verified (Milestone 1 demo)',
        'Raw Password': 'Never stored',
      },
    );
    notifyListeners();
    return null;
  }

  String? signIn({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    final emailErr = SteadfastValidators.validateEmail(normalizedEmail);
    if (emailErr != null) {
      _logEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.failed,
        title: 'Sign-in rejected (invalid email)',
        summary: emailErr,
        emailOverride: normalizedEmail.isEmpty ? 'unknown' : normalizedEmail,
        details: {'Email Format': 'Failed', 'Raw Password': 'Never stored'},
      );
      notifyListeners();
      return emailErr;
    }

    final expected = _demoCredentials[normalizedEmail];
    if (expected == null || expected != password) {
      const msg =
          'Email or password did not match a local account. Try Sign Up or Demo Access.';
      _logEvent(
        stage: ValidationStage.signIn,
        status: ValidationStatus.failed,
        title: 'Sign-in attempt failed',
        summary: expected == null
            ? 'Account not found locally.'
            : 'Password mismatch.',
        emailOverride: normalizedEmail,
        details: {
          'Email Format': 'Passed',
          'Account Exists': expected != null ? 'Yes' : 'No',
          'Credential Match': 'Failed',
          'Raw Password': 'Never stored',
        },
      );
      notifyListeners();
      return msg;
    }

    if (userProfile.email != normalizedEmail) {
      userProfile = userProfile.copyWith(email: normalizedEmail);
    }
    isSignedIn = true;
    _logEvent(
      stage: ValidationStage.signIn,
      status: ValidationStatus.passed,
      title: 'Signed in successfully',
      summary: 'Credentials validated for $normalizedEmail.',
      details: {
        'Email': normalizedEmail,
        'Credential Match': 'Passed (Milestone 1 local session)',
        'Raw Password': 'Never stored',
      },
    );
    notifyListeners();
    return null;
  }

  void enterDemoSession() {
    isSignedIn = true;
    _logEvent(
      stage: ValidationStage.signIn,
      status: ValidationStatus.info,
      title: 'Entered Demo Session',
      summary: 'Bypassed local login for Milestone 1 preview.',
      details: {'Mode': 'Demo Preview', 'Email': userProfile.email},
    );
    notifyListeners();
  }

  void signOut() {
    isSignedIn = false;
    _logEvent(
      stage: ValidationStage.signOut,
      status: ValidationStatus.info,
      title: 'User signed out',
      summary: '${userProfile.email} ended the active session.',
      details: {'Session': 'Ended'},
    );
    notifyListeners();
  }

  // --- Profile editing ---
  String? updateProfile({
    required String fullName,
    required String email,
    required String phone,
    required String bio,
    required String goal,
    required FaithTradition faith,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final nameErr = SteadfastValidators.validateFullName(fullName);
    final emailErr = SteadfastValidators.validateEmail(normalizedEmail);
    final phoneErr = SteadfastValidators.validatePhone(phone);
    final firstError = nameErr ?? emailErr ?? phoneErr;

    if (firstError != null) {
      _logEvent(
        stage: ValidationStage.profileEdit,
        status: ValidationStatus.failed,
        title: 'Profile update blocked',
        summary: firstError,
        details: {
          'Name Check': nameErr == null ? 'Passed' : 'Failed',
          'Email Check': emailErr == null ? 'Passed' : 'Failed',
          'Phone Check': phoneErr == null ? 'Passed' : 'Failed',
        },
      );
      notifyListeners();
      return firstError;
    }

    userProfile = userProfile.copyWith(
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      bio: bio.trim(),
      goal: goal.trim(),
      faith: faith,
    );

    _logEvent(
      stage: ValidationStage.profileEdit,
      status: ValidationStatus.passed,
      title: 'Profile updated',
      summary: '${userProfile.fullName} saved validated profile details.',
      details: {
        'Full Name': userProfile.fullName,
        'Email': userProfile.email,
        'Phone': userProfile.phone.isEmpty ? 'Not provided' : userProfile.phone,
        'Faith Tradition': userProfile.faith.label,
        '30-Day Goal': userProfile.goal.isEmpty ? 'Not set' : userProfile.goal,
        'Bio Length': '${userProfile.bio.length} chars',
      },
    );
    notifyListeners();
    return null;
  }

  // --- App settings ---
  void updateSettings(AppSettings updated, {String? changeNote}) {
    settings = updated;
    _logEvent(
      stage: ValidationStage.settings,
      status: ValidationStatus.info,
      title: changeNote ?? 'App settings updated',
      summary: 'Preferences saved for ${userProfile.email}.',
      details: {
        'Notifications': settings.pushNotifications ? 'On' : 'Off',
        'Morning Reminder': _formatTimeOfDay(settings.morningReminder),
        'Night Reminder': _formatTimeOfDay(settings.nightReminder),
        'Sound & Haptics': settings.soundAndHaptics ? 'On' : 'Off',
        'Daily Quote': settings.showDailyQuote ? 'Shown' : 'Hidden',
        'Privacy Blur': settings.privacyBlurEnabled ? 'On' : 'Off',
        'App PIN Lock': settings.requireAppPin ? 'Enabled' : 'Disabled',
      },
    );
    notifyListeners();
  }

  // --- Payment card validation (never stores raw card number or CVV) ---
  CardValidationResult addCardWithValidation({
    required String cardholderName,
    required String cardNumber,
    required String expiry,
    required String cvv,
    required String billingEmail,
    bool setAsDefault = true,
  }) {
    final digits = SteadfastValidators.digitsOnly(cardNumber);
    final brand = SteadfastValidators.detectCardBrand(digits);
    final nameErr = SteadfastValidators.validateFullName(cardholderName);
    final emailErr = SteadfastValidators.validateEmail(billingEmail);
    final luhnOk = SteadfastValidators.passesLuhnCheck(digits);
    final expiryOk = SteadfastValidators.isValidExpiry(expiry);
    final cvvOk = SteadfastValidators.isValidCvv(cvv, brand: brand);

    final firstError =
        nameErr ??
        (!luhnOk ? 'Card number failed validation (check digits).' : null) ??
        (!expiryOk ? 'Enter a valid future expiry date (MM/YY).' : null) ??
        (!cvvOk
            ? 'Enter a valid ${brand == 'American Express' ? '4' : '3'}-digit security code.'
            : null) ??
        emailErr;

    final maskedPreview = digits.length >= 4
        ? '•••• ${digits.substring(digits.length - 4)}'
        : 'Invalid length';

    if (firstError != null) {
      _logEvent(
        stage: ValidationStage.paymentCard,
        status: ValidationStatus.failed,
        title: 'Card validation failed',
        summary: firstError,
        emailOverride: billingEmail.trim().isEmpty
            ? userProfile.email
            : billingEmail.trim().toLowerCase(),
        details: {
          'Detected Brand': brand,
          'Card Preview': maskedPreview,
          'Cardholder Check': nameErr == null ? 'Passed' : 'Failed',
          'Luhn Check': luhnOk ? 'Passed' : 'Failed',
          'Expiry Check': expiryOk ? 'Passed' : 'Failed',
          'CVV Length Check': cvvOk ? 'Passed' : 'Failed',
          'Billing Email Check': emailErr == null ? 'Passed' : 'Failed',
          'Raw Number / CVV': 'Never stored',
        },
      );
      notifyListeners();
      return CardValidationResult(success: false, message: firstError);
    }

    final parsedExpiry = SteadfastValidators.parseExpiry(expiry)!;
    final last4 = digits.substring(digits.length - 4);
    final makeDefault = setAsDefault || savedCards.isEmpty;

    if (makeDefault) {
      for (var i = 0; i < savedCards.length; i++) {
        savedCards[i] = savedCards[i].copyWith(isDefault: false);
      }
    }

    final token =
        'tok_demo_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
    final card = PaymentCardRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      cardholderName: cardholderName.trim(),
      brand: brand,
      last4: last4,
      expiryMonth: parsedExpiry.month,
      expiryYear: parsedExpiry.year,
      billingEmail: billingEmail.trim().toLowerCase(),
      isDefault: makeDefault,
      verificationStatus: 'Validated (Demo Token)',
      processorRef: token,
      addedAt: DateTime.now(),
    );

    savedCards.insert(0, card);
    _logEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.passed,
      title: '$brand •••• $last4 validated',
      summary: 'Card passed Luhn, expiry, and CVV checks (tokenized demo).',
      emailOverride: card.billingEmail,
      details: {
        'Cardholder': card.cardholderName,
        'Brand': card.brand,
        'Last 4 Digits': card.last4,
        'Expiry': card.formattedExpiry,
        'Billing Email': card.billingEmail,
        'Luhn Check': 'Passed',
        'CVV Format': 'Passed (not stored)',
        'Default Card': card.isDefault ? 'Yes' : 'No',
        'Token Ref': card.processorRef,
        'Raw Number / CVV': 'Never stored',
      },
    );
    notifyListeners();
    return CardValidationResult(
      success: true,
      message:
          '$brand ending in $last4 added and logged in your Validation Inbox.',
      card: card,
    );
  }

  void setDefaultCard(String cardId) {
    for (var i = 0; i < savedCards.length; i++) {
      final c = savedCards[i];
      savedCards[i] = c.copyWith(isDefault: c.id == cardId);
    }
    _logEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.info,
      title: 'Default payment card changed',
      summary: 'Updated primary card selection.',
      details: {'Card ID': cardId},
    );
    notifyListeners();
  }

  void removeCard(String cardId) {
    final index = savedCards.indexWhere((c) => c.id == cardId);
    if (index == -1) return;
    final removed = savedCards.removeAt(index);
    if (removed.isDefault && savedCards.isNotEmpty) {
      savedCards[0] = savedCards[0].copyWith(isDefault: true);
    }
    _logEvent(
      stage: ValidationStage.paymentCard,
      status: ValidationStatus.warning,
      title: '${removed.brand} •••• ${removed.last4} removed',
      summary: 'Card detached from user profile.',
      details: {'Brand': removed.brand, 'Last 4 Digits': removed.last4},
    );
    notifyListeners();
  }

  void clearValidationLogs() {
    validationEvents.clear();
    notifyListeners();
  }

  // --- Existing check-in & timer methods ---
  void _startCountdownTicker() {
    _stopCountdownTicker();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (nightTimeRemaining <= Duration.zero) {
        nightUnlockAt = null;
        _stopCountdownTicker();
      }
      notifyListeners();
    });
  }

  void _stopCountdownTicker() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void nextQuote() {
    _quoteIndex = (_quoteIndex + 1) % quotes.length;
    notifyListeners();
  }

  void updateFaith(FaithTradition value) {
    userProfile = userProfile.copyWith(faith: value);
    _logEvent(
      stage: ValidationStage.profileEdit,
      status: ValidationStatus.info,
      title: 'Faith tradition changed',
      summary: 'Updated spiritual guide to ${value.label}.',
      details: {'Faith Tradition': value.label},
    );
    notifyListeners();
  }

  void updateReminderTime(CheckInPeriod period, TimeOfDay time) {
    if (period == CheckInPeriod.morning) {
      updateSettings(
        settings.copyWith(morningReminder: time),
        changeNote: 'Morning reminder updated',
      );
    } else {
      updateSettings(
        settings.copyWith(nightReminder: time),
        changeNote: 'Night reminder updated',
      );
    }
  }

  DayOutcome submitCheckIn({
    required CheckInPeriod period,
    required MoodOption mood,
    required bool stayedClean,
    required int urgeLevel,
    required List<String> triggers,
    required String note,
  }) {
    if (!canCheckIn(period)) return todayOutcome;

    if (period == CheckInPeriod.morning) {
      morningDone = true;
      _activeCooldownTotal = eveningCooldown;
      nightUnlockAt = DateTime.now().add(eveningCooldown);
      _startCountdownTicker();
    } else {
      nightDone = true;
      nightUnlockAt = null;
      _stopCountdownTicker();
    }

    consecutiveMissedDays = 0;
    final cleanNote = note.trim();
    entries.insert(
      0,
      CheckInEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        dayNumber: currentDay,
        timestamp: DateTime.now(),
        period: period,
        mood: mood,
        stayedClean: stayedClean,
        urgeLevel: urgeLevel,
        triggers: List.unmodifiable(triggers),
        note: cleanNote,
      ),
    );

    if (morningDone && nightDone && !_countedFullDayToday) {
      _countedFullDayToday = true;
      streakDays += 1;
    }

    _logEvent(
      stage: ValidationStage.survey,
      status: stayedClean ? ValidationStatus.passed : ValidationStatus.warning,
      title: 'Day $currentDay · ${period.label}',
      summary:
          'Mood: ${mood.label} · Urge: $urgeLevel/5 · ${stayedClean ? 'Clean' : 'Slipped'}',
      details: {
        'Day': '$currentDay of $totalCommitmentDays',
        'Period': period.label,
        'Mood': mood.label,
        'Stayed Clean': stayedClean ? 'Yes' : 'No',
        'Urge Level': '$urgeLevel / 5',
        'Triggers': triggers.isEmpty ? 'None selected' : triggers.join(', '),
        'Note': cleanNote.isEmpty ? 'No note' : cleanNote,
      },
    );

    notifyListeners();
    return todayOutcome;
  }

  void submitMissedSurvey({required String reason, required String note}) {
    final cleanNote = note.trim();
    missedSurveys.insert(
      0,
      MissedDaySurvey(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        dayNumber: currentDay,
        timestamp: DateTime.now(),
        reason: reason,
        note: cleanNote,
      ),
    );
    morningDone = false;
    nightDone = false;
    _countedFullDayToday = false;
    nightUnlockAt = null;
    _stopCountdownTicker();
    streakDays = 0;
    if (consecutiveMissedDays < maxConsecutiveMissedDays) {
      consecutiveMissedDays += 1;
    }

    _logEvent(
      stage: ValidationStage.missedSurvey,
      status: ValidationStatus.warning,
      title: 'Day $currentDay · Missed check-in survey',
      summary:
          'Reason: $reason ($consecutiveMissedDays/$maxConsecutiveMissedDays missed)',
      details: {
        'Day': '$currentDay of $totalCommitmentDays',
        'Barrier': reason,
        'Missed Count': '$consecutiveMissedDays / $maxConsecutiveMissedDays',
        'Note': cleanNote.isEmpty ? 'No note' : cleanNote,
      },
    );
    notifyListeners();
  }

  void startTenSecondTestCountdown() {
    if (isAccountLocked || nightDone) return;
    morningDone = true;
    _activeCooldownTotal = const Duration(seconds: 10);
    nightUnlockAt = DateTime.now().add(const Duration(seconds: 10));
    _startCountdownTicker();
    notifyListeners();
  }

  void unlockNightNowForDemo() {
    if (isAccountLocked || nightDone) return;
    morningDone = true;
    nightUnlockAt = null;
    _stopCountdownTicker();
    notifyListeners();
  }

  void simulateNextDay() {
    if (currentDay < totalCommitmentDays) {
      currentDay += 1;
    }
    morningDone = false;
    nightDone = false;
    _countedFullDayToday = false;
    nightUnlockAt = null;
    _stopCountdownTicker();
    notifyListeners();
  }

  void triggerDemoLockout() {
    _stopCountdownTicker();
    consecutiveMissedDays = maxConsecutiveMissedDays;
    notifyListeners();
  }

  void resetDemoAccount() {
    currentDay = 1;
    streakDays = 0;
    consecutiveMissedDays = 0;
    morningDone = false;
    nightDone = false;
    _countedFullDayToday = false;
    nightUnlockAt = null;
    _stopCountdownTicker();
    entries.clear();
    missedSurveys.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _stopCountdownTicker();
    super.dispose();
  }
}
