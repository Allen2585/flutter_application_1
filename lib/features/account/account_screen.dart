import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../checkin/checkin_models.dart';

class AccountHubSection extends StatelessWidget {
  const AccountHubSection({super.key, required this.store});

  final SteadfastStore store;

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: const Text('Sign out of Steadfast?'),
            content: const Text(
              'You can sign back in anytime. In Milestone 1 demo mode, your session stays in memory until the app restarts.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Sign Out'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      store.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final profile = store.userProfile;
        PaymentCardRecord? defaultCard;
        for (final card in store.savedCards) {
          if (card.isDefault) {
            defaultCard = card;
            break;
          }
        }
        defaultCard ??= store.savedCards.isNotEmpty
            ? store.savedCards.first
            : null;

        final cardSummary = defaultCard == null
            ? 'No card added yet'
            : '${defaultCard.brand} •••• ${defaultCard.last4} (${store.savedCards.length} saved)';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AccountCard(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF102420), AppColors.surface],
              ),
              borderColor: AppColors.emerald.withValues(alpha: 0.35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.emeraldBright,
                              AppColors.emerald,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            profile.initials,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    profile.fullName,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                                if (profile.isEmailVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 16,
                                    color: AppColors.emeraldBright,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.emerald.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.emerald.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Text(
                                profile.faith.label,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.emeraldBright,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (profile.bio.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      profile.bio,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  if (profile.goal.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.flag_rounded,
                          size: 15,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Goal: ${profile.goal}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.emeraldBright,
                        side: BorderSide(
                          color: AppColors.emerald.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => EditProfileScreen(store: store),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit Profile'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _AccountCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _AccountMenuTile(
                    icon: Icons.manage_accounts_rounded,
                    iconColor: AppColors.emeraldBright,
                    title: 'Edit Profile',
                    subtitle: 'Name, email, phone, goal & faith tradition',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => EditProfileScreen(store: store),
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _AccountMenuTile(
                    icon: Icons.settings_rounded,
                    iconColor: const Color(0xFF38BDF8),
                    title: 'App Settings',
                    subtitle: store.settings.pushNotifications
                        ? 'Notifications on · Reminders & privacy'
                        : 'Notifications off · Reminders & privacy',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AppSettingsScreen(store: store),
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _AccountMenuTile(
                    icon: Icons.credit_card_rounded,
                    iconColor: AppColors.amber,
                    title: 'Payment Cards',
                    subtitle: cardSummary,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PaymentCardsScreen(store: store),
                        ),
                      );
                    },
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  _AccountMenuTile(
                    icon: Icons.logout_rounded,
                    iconColor: AppColors.rose,
                    title: 'Sign Out',
                    subtitle: 'Return to Sign In / Sign Up screen',
                    titleColor: AppColors.rose,
                    onTap: () => _confirmSignOut(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.store});

  final SteadfastStore store;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _goalCtrl;
  late FaithTradition _faith;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final p = widget.store.userProfile;
    _nameCtrl = TextEditingController(text: p.fullName);
    _emailCtrl = TextEditingController(text: p.email);
    _phoneCtrl = TextEditingController(text: p.phone);
    _bioCtrl = TextEditingController(text: p.bio);
    _goalCtrl = TextEditingController(text: p.goal);
    _faith = p.faith;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  String? get _nameError => _nameCtrl.text.isEmpty
      ? null
      : SteadfastValidators.validateFullName(_nameCtrl.text);

  String? get _emailError => _emailCtrl.text.isEmpty
      ? null
      : SteadfastValidators.validateEmail(_emailCtrl.text);

  String? get _phoneError => _phoneCtrl.text.isEmpty
      ? null
      : SteadfastValidators.validatePhone(_phoneCtrl.text);

  void _onChanged(String _) {
    setState(() {
      if (_errorMessage != null) _errorMessage = null;
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final error = widget.store.updateProfile(
      fullName: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      bio: _bioCtrl.text,
      goal: _goalCtrl.text,
      faith: _faith,
    );

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Profile saved and logged in Validation Inbox.',
            style: TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Edit Profile'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (_errorMessage != null) ...[
                  _ErrorBanner(message: _errorMessage!),
                  const SizedBox(height: AppSpacing.md),
                ],
                _AccountCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Personal Details',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          suffixIcon: _statusIcon(_nameCtrl.text, _nameError),
                          errorText: _nameError,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: const Icon(Icons.mail_outline_rounded),
                          suffixIcon: _statusIcon(_emailCtrl.text, _emailError),
                          errorText: _emailError,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          labelText: 'Phone Number (Optional)',
                          hintText: '+234 800 000 0000',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          suffixIcon: _statusIcon(_phoneCtrl.text, _phoneError),
                          errorText: _phoneError,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.psychology_outlined,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<FaithTradition>(
                                  value: _faith,
                                  isExpanded: true,
                                  dropdownColor: AppColors.surfaceElevated,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textPrimary,
                                  ),
                                  items: FaithTradition.values.map((t) {
                                    return DropdownMenuItem<FaithTradition>(
                                      value: t,
                                      child: Text(t.label),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _faith = value);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _AccountCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Personal Commitment',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _goalCtrl,
                        maxLength: 120,
                        maxLines: 2,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: const InputDecoration(
                          labelText: '30-Day Goal',
                          hintText: 'What does finishing 30 days mean to you?',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextField(
                        controller: _bioCtrl,
                        maxLength: 160,
                        maxLines: 3,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: const InputDecoration(
                          labelText: 'Short Bio / Accountability Note',
                          hintText: 'A short reminder about why you started.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text(
                    'Save Profile Changes',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key, required this.store});

  final SteadfastStore store;

  Future<void> _pickReminder(BuildContext context, CheckInPeriod period) async {
    final initial = period == CheckInPeriod.morning
        ? store.settings.morningReminder
        : store.settings.nightReminder;
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !context.mounted) return;
    store.updateReminderTime(period, picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('App Settings'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final s = store.settings;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _AccountCard(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'NOTIFICATIONS & REMINDERS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                          ),
                          SwitchListTile(
                            title: const Text('Push notifications'),
                            subtitle: const Text(
                              'Remind me about morning, night, and reading sessions',
                            ),
                            value: s.pushNotifications,
                            onChanged: (v) {
                              store.updateSettings(
                                s.copyWith(pushNotifications: v),
                                changeNote: v
                                    ? 'Push notifications turned on'
                                    : 'Push notifications turned off',
                              );
                            },
                          ),
                          const Divider(color: AppColors.border, height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.wb_sunny_rounded,
                              color: AppColors.amber,
                            ),
                            title: const Text('Morning reminder time'),
                            trailing: Text(
                              s.morningReminder.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                            onTap: () =>
                                _pickReminder(context, CheckInPeriod.morning),
                          ),
                          const Divider(color: AppColors.border, height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.nightlight_round,
                              color: AppColors.emeraldBright,
                            ),
                            title: const Text('Night reminder time'),
                            trailing: Text(
                              s.nightReminder.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                            onTap: () =>
                                _pickReminder(context, CheckInPeriod.night),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _AccountCard(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              'EXPERIENCE & PRIVACY',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                          ),
                          SwitchListTile(
                            title: const Text('Sound & haptics'),
                            subtitle: const Text(
                              'Subtle vibration during celebrations and check-ins',
                            ),
                            value: s.soundAndHaptics,
                            onChanged: (v) {
                              store.updateSettings(
                                s.copyWith(soundAndHaptics: v),
                                changeNote: v
                                    ? 'Sound & haptics enabled'
                                    : 'Sound & haptics disabled',
                              );
                            },
                          ),
                          const Divider(color: AppColors.border, height: 1),
                          SwitchListTile(
                            title: const Text('Show daily quote'),
                            subtitle: const Text(
                              'Display rotating encouragement cards on Today',
                            ),
                            value: s.showDailyQuote,
                            onChanged: (v) {
                              store.updateSettings(
                                s.copyWith(showDailyQuote: v),
                                changeNote: v
                                    ? 'Daily quote shown'
                                    : 'Daily quote hidden',
                              );
                            },
                          ),
                          const Divider(color: AppColors.border, height: 1),
                          SwitchListTile(
                            title: const Text('Privacy blur on app switch'),
                            subtitle: const Text(
                              'Hide personal check-in notes in recent apps',
                            ),
                            value: s.privacyBlurEnabled,
                            onChanged: (v) {
                              store.updateSettings(
                                s.copyWith(privacyBlurEnabled: v),
                                changeNote: v
                                    ? 'Privacy blur enabled'
                                    : 'Privacy blur disabled',
                              );
                            },
                          ),
                          const Divider(color: AppColors.border, height: 1),
                          SwitchListTile(
                            title: const Text('Require app PIN lock'),
                            subtitle: const Text(
                              'Lock preference logged (native PIN arrives in Milestone 2)',
                            ),
                            value: s.requireAppPin,
                            onChanged: (v) {
                              store.updateSettings(
                                s.copyWith(requireAppPin: v),
                                changeNote: v
                                    ? 'App PIN lock enabled'
                                    : 'App PIN lock disabled',
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Every change is saved immediately and recorded in your Admin Validation Inbox.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class PaymentCardsScreen extends StatelessWidget {
  const PaymentCardsScreen({super.key, required this.store});

  final SteadfastStore store;

  Future<void> _confirmRemove(
    BuildContext context,
    PaymentCardRecord card,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: AppColors.surface,
            title: Text('Remove ${card.brand} •••• ${card.last4}?'),
            content: const Text(
              'This card will be removed from your saved methods and logged in your Validation Inbox.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.rose,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Remove'),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !context.mounted) return;
    store.removeCard(card.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Removed ${card.brand} •••• ${card.last4}.',
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
  }

  void _openAddCard(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AddCardScreen(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Payment Cards'),
        actions: [
          TextButton.icon(
            onPressed: () => _openAddCard(context),
            icon: const Icon(Icons.add_rounded, color: AppColors.emeraldBright),
            label: const Text(
              'Add',
              style: TextStyle(
                color: AppColors.emeraldBright,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _AccountCard(
                      borderColor: AppColors.amber.withValues(alpha: 0.35),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            color: AppColors.amber,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Milestone 1 preview: cards are validated locally and converted to demo tokens. '
                              'Raw card numbers and CVVs are never stored. Connect Stripe or Paystack before live payments.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (store.savedCards.isEmpty)
                      _AccountCard(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.credit_card_outlined,
                              size: 40,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'No payment cards saved yet',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Add a card to test full validation checks and see results appear in your Admin Inbox.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.emerald,
                                foregroundColor: AppColors.background,
                              ),
                              onPressed: () => _openAddCard(context),
                              icon: const Icon(Icons.add_card_rounded),
                              label: const Text('Add Payment Card'),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      ...store.savedCards.map(
                        (card) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SavedCardTile(
                            card: card,
                            onSetDefault: card.isDefault
                                ? null
                                : () => store.setDefaultCard(card.id),
                            onRemove: () => _confirmRemove(context, card),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: AppColors.background,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _openAddCard(context),
                        icon: const Icon(Icons.add_card_rounded),
                        label: const Text(
                          'Add Another Card',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key, required this.store});

  final SteadfastStore store;

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _numberCtrl = TextEditingController();
  final TextEditingController _expiryCtrl = TextEditingController();
  final TextEditingController _cvvCtrl = TextEditingController();
  late final TextEditingController _emailCtrl;

  bool _obscureCvv = true;
  bool _setAsDefault = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.store.userProfile.email);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    setState(() {
      if (_errorMessage != null) _errorMessage = null;
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final result = widget.store.addCardWithValidation(
      cardholderName: _nameCtrl.text,
      cardNumber: _numberCtrl.text,
      expiry: _expiryCtrl.text,
      cvv: _cvvCtrl.text,
      billingEmail: _emailCtrl.text,
      setAsDefault: _setAsDefault,
    );

    if (!result.success) {
      setState(() => _errorMessage = result.message);
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppColors.surfaceElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            result.message,
            style: const TextStyle(color: AppColors.textPrimary),
          ),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final brand = SteadfastValidators.detectCardBrand(_numberCtrl.text);
    final nameValid =
        SteadfastValidators.validateFullName(_nameCtrl.text) == null;
    final luhnValid = SteadfastValidators.passesLuhnCheck(_numberCtrl.text);
    final expiryValid = SteadfastValidators.isValidExpiry(_expiryCtrl.text);
    final cvvValid = SteadfastValidators.isValidCvv(
      _cvvCtrl.text,
      brand: brand,
    );
    final emailValid =
        SteadfastValidators.validateEmail(_emailCtrl.text) == null;
    final expectedCvvDigits = brand == 'American Express' ? 4 : 3;

    final previewNumber = _numberCtrl.text.trim().isEmpty
        ? '•••• •••• •••• ••••'
        : _numberCtrl.text.trim();
    final previewName = _nameCtrl.text.trim().isEmpty
        ? 'CARDHOLDER NAME'
        : _nameCtrl.text.trim().toUpperCase();
    final previewExpiry = _expiryCtrl.text.trim().isEmpty
        ? 'MM/YY'
        : _expiryCtrl.text.trim();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Add Payment Card'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF0E2920),
                        Color(0xFF132230),
                        AppColors.surface,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.emerald.withValues(alpha: 0.4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.contactless_rounded,
                            color: AppColors.emeraldBright,
                            size: 26,
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.emerald.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Text(
                              brand.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: AppColors.emeraldBright,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        previewNumber,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.8,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'CARDHOLDER',
                                  style: TextStyle(
                                    fontSize: 9,
                                    letterSpacing: 1.1,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  previewName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'EXPIRES',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1.1,
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                previewExpiry,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (_errorMessage != null) ...[
                  _ErrorBanner(message: _errorMessage!),
                  const SizedBox(height: AppSpacing.md),
                ],
                _AccountCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          labelText: 'Cardholder Name',
                          hintText: 'Name printed on the card',
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                          suffixIcon: _boolIcon(
                            _nameCtrl.text.isNotEmpty,
                            nameValid,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _numberCtrl,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [_CardNumberInputFormatter()],
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        decoration: InputDecoration(
                          labelText: 'Card Number',
                          hintText: '0000 0000 0000 0000',
                          prefixIcon: const Icon(Icons.credit_card_rounded),
                          suffixIcon: _boolIcon(
                            _numberCtrl.text.isNotEmpty,
                            luhnValid,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _expiryCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [_ExpiryDateInputFormatter()],
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              onChanged: _onChanged,
                              decoration: InputDecoration(
                                labelText: 'Expiry (MM/YY)',
                                hintText: '08/29',
                                prefixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                ),
                                suffixIcon: _boolIcon(
                                  _expiryCtrl.text.isNotEmpty,
                                  expiryValid,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _cvvCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              obscureText: _obscureCvv,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(
                                  expectedCvvDigits,
                                ),
                              ],
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              onChanged: _onChanged,
                              decoration: InputDecoration(
                                labelText: 'CVV ($expectedCvvDigits digits)',
                                hintText: expectedCvvDigits == 4
                                    ? '0000'
                                    : '000',
                                prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _obscureCvv
                                      ? 'Show CVV'
                                      : 'Hide CVV',
                                  onPressed: () {
                                    setState(() => _obscureCvv = !_obscureCvv);
                                  },
                                  icon: Icon(
                                    _obscureCvv
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 19,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(color: AppColors.textPrimary),
                        onChanged: _onChanged,
                        onSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          labelText: 'Billing Email',
                          hintText: 'you@example.com',
                          prefixIcon: const Icon(Icons.mail_outline_rounded),
                          suffixIcon: _boolIcon(
                            _emailCtrl.text.isNotEmpty,
                            emailValid,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.emerald,
                        checkColor: AppColors.background,
                        title: const Text(
                          'Set as default payment card',
                          style: TextStyle(fontSize: 13),
                        ),
                        value: _setAsDefault,
                        onChanged: (v) {
                          setState(() => _setAsDefault = v ?? true);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _AccountCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LIVE VALIDATION CHECKS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: AppColors.emeraldBright,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _CheckRow(
                        label: 'Cardholder name entered',
                        met: nameValid,
                      ),
                      const SizedBox(height: 6),
                      _CheckRow(
                        label: 'Card number passes Luhn check',
                        met: luhnValid,
                      ),
                      const SizedBox(height: 6),
                      _CheckRow(
                        label: 'Future expiry date (MM/YY)',
                        met: expiryValid,
                      ),
                      const SizedBox(height: 6),
                      _CheckRow(
                        label: 'Valid $expectedCvvDigits-digit CVV',
                        met: cvvValid,
                      ),
                      const SizedBox(height: 6),
                      _CheckRow(label: 'Valid billing email', met: emailValid),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _submit,
                  icon: const Icon(Icons.verified_user_rounded),
                  label: const Text(
                    'Validate & Save Card',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Demo mode only: no real charge is made, and raw card numbers or CVVs are never stored.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedCardTile extends StatelessWidget {
  const _SavedCardTile({
    required this.card,
    required this.onSetDefault,
    required this.onRemove,
  });

  final PaymentCardRecord card;
  final VoidCallback? onSetDefault;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return _AccountCard(
      borderColor: card.isDefault
          ? AppColors.emerald.withValues(alpha: 0.5)
          : AppColors.border,
      gradient: card.isDefault
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E2920), AppColors.surface],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.credit_card_rounded,
                color: AppColors.emeraldBright,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${card.brand} •••• ${card.last4}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (card.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.emerald.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emeraldBright,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${card.cardholderName} · Exp ${card.formattedExpiry}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${card.verificationStatus} · Ref: ${card.processorRef}',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onSetDefault != null)
                TextButton(
                  onPressed: onSetDefault,
                  child: const Text(
                    'Set Default',
                    style: TextStyle(color: AppColors.emeraldBright),
                  ),
                ),
              TextButton(
                onPressed: onRemove,
                child: const Text(
                  'Remove',
                  style: TextStyle(color: AppColors.rose),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.child,
    this.gradient,
    this.borderColor,
    this.padding,
  });

  final Widget child;
  final Gradient? gradient;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: gradient == null ? AppColors.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}

class _AccountMenuTile extends StatelessWidget {
  const _AccountMenuTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: titleColor ?? AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.rose.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.rose.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.rose,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          met
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: met ? AppColors.emeraldBright : AppColors.textMuted,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: met ? FontWeight.w600 : FontWeight.w500,
            color: met ? AppColors.emeraldBright : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

Widget? _statusIcon(String text, String? error) {
  if (text.isEmpty) return null;
  return Icon(
    error == null ? Icons.check_circle_rounded : Icons.error_outline_rounded,
    color: error == null ? AppColors.emeraldBright : AppColors.rose,
    size: 20,
  );
}

Widget? _boolIcon(bool hasInput, bool valid) {
  if (!hasInput) return null;
  return Icon(
    valid ? Icons.check_circle_rounded : Icons.error_outline_rounded,
    color: valid ? AppColors.emeraldBright : AppColors.rose,
    size: 20,
  );
}

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = SteadfastValidators.digitsOnly(newValue.text);
    final clipped = digits.length > 19 ? digits.substring(0, 19) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < clipped.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clipped[i]);
    }
    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class _ExpiryDateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = SteadfastValidators.digitsOnly(newValue.text);
    final clipped = digits.length > 4 ? digits.substring(0, 4) : digits;
    final formatted = clipped.length <= 2
        ? clipped
        : '${clipped.substring(0, 2)}/${clipped.substring(2)}';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
