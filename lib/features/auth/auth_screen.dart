import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../checkin/checkin_models.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.store});

  final SteadfastStore store;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _fullNameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  FaithTradition _selectedFaith = FaithTradition.christianity;
  String? _errorMessage;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(bool signUp) {
    if (_isSignUp == signUp) return;
    setState(() {
      _isSignUp = signUp;
      _errorMessage = null;
    });
  }

  void _onFieldChanged(String _) {
    setState(() {
      if (_errorMessage != null) {
        _errorMessage = null;
      }
    });
  }

  Future<void> _handleForgotPassword() async {
    FocusScope.of(context).unfocus();
    final error = await widget.store.sendPasswordReset(_emailCtrl.text);
    if (!mounted) return;
    setState(() => _errorMessage = error);
    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Reset link sent! Check your email inbox and spam folder.',
          ),
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    FocusScope.of(context).unfocus();
    final error = await widget.store.signInWithGoogle();
    if (!mounted) return;
    if (error != null) {
      setState(() => _errorMessage = error);
    }
  }

  Future<void> _handleSubmit() async {
    FocusScope.of(context).unfocus();

    final String? error;
    if (_isSignUp) {
      error = await widget.store.signUp(
        fullName: _fullNameCtrl.text,
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
        confirmPassword: _confirmCtrl.text,
        phone: _phoneCtrl.text,
        faith: _selectedFaith,
        acceptedTerms: _acceptedTerms,
      );
    } else {
      error = await widget.store.signIn(
        email: _emailCtrl.text,
        password: _passwordCtrl.text,
      );
    }

    if (mounted) {
      setState(() => _errorMessage = error);
    }
  }

  String? get _liveNameError {
    if (!_isSignUp || _fullNameCtrl.text.isEmpty) return null;
    return SteadfastValidators.validateFullName(_fullNameCtrl.text);
  }

  String? get _liveEmailError {
    if (_emailCtrl.text.isEmpty) return null;
    return SteadfastValidators.validateEmail(_emailCtrl.text);
  }

  String? get _livePhoneError {
    if (!_isSignUp || _phoneCtrl.text.isEmpty) return null;
    return SteadfastValidators.validatePhone(_phoneCtrl.text);
  }

  Widget? _buildCheckSuffix(String text, String? error) {
    if (text.isEmpty) return null;
    return Icon(
      error == null ? Icons.check_circle_rounded : Icons.error_outline_rounded,
      color: error == null ? AppColors.emeraldBright : AppColors.rose,
      size: 20,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pass = _passwordCtrl.text;
    final hasMinLength = pass.length >= 8;
    final hasLetterAndDigit =
        RegExp(r'[A-Za-z]').hasMatch(pass) && RegExp(r'\d').hasMatch(pass);
    final passwordsMatch = pass.isNotEmpty && pass == _confirmCtrl.text;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildModeToggle(),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _isSignUp ? 'Create your account' : 'Welcome back',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isSignUp
                              ? 'Start your 30-day commitment with morning and night check-ins.'
                              : 'Sign in to continue your streak and check-in log.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (_errorMessage != null) ...[
                          _buildErrorBanner(_errorMessage!),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (_isSignUp) ...[
                          TextField(
                            controller: _fullNameCtrl,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            onChanged: _onFieldChanged,
                            decoration: InputDecoration(
                              labelText: 'Full Name',
                              hintText: 'e.g., Daniel Okafor',
                              prefixIcon: const Icon(
                                Icons.person_outline_rounded,
                              ),
                              suffixIcon: _buildCheckSuffix(
                                _fullNameCtrl.text,
                                _liveNameError,
                              ),
                              errorText: _liveNameError,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          style: const TextStyle(color: AppColors.textPrimary),
                          onChanged: _onFieldChanged,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            hintText: 'you@example.com',
                            prefixIcon: const Icon(Icons.mail_outline_rounded),
                            suffixIcon: _buildCheckSuffix(
                              _emailCtrl.text,
                              _liveEmailError,
                            ),
                            errorText: _liveEmailError,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (_isSignUp) ...[
                          TextField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            onChanged: _onFieldChanged,
                            decoration: InputDecoration(
                              labelText: 'Phone Number (Optional)',
                              hintText: '+234 800 000 0000',
                              prefixIcon: const Icon(Icons.phone_outlined),
                              suffixIcon: _buildCheckSuffix(
                                _phoneCtrl.text,
                                _livePhoneError,
                              ),
                              errorText: _livePhoneError,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildFaithPicker(),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        TextField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          textInputAction: _isSignUp
                              ? TextInputAction.next
                              : TextInputAction.done,
                          autofillHints: [
                            _isSignUp
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          style: const TextStyle(color: AppColors.textPrimary),
                          onChanged: _onFieldChanged,
                          onSubmitted: _isSignUp
                              ? null
                              : (_) => _handleSubmit(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: _isSignUp
                                ? 'At least 8 characters'
                                : 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        if (!_isSignUp) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _handleForgotPassword,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Forgot password?',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.emeraldBright,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                        if (_isSignUp) ...[
                          const SizedBox(height: AppSpacing.sm),
                          TextField(
                            controller: _confirmCtrl,
                            obscureText: _obscureConfirm,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                            ),
                            onChanged: _onFieldChanged,
                            onSubmitted: (_) => _handleSubmit(),
                            decoration: InputDecoration(
                              labelText: 'Confirm Password',
                              hintText: 'Re-enter your password',
                              prefixIcon: const Icon(Icons.lock_reset_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscureConfirm
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () {
                                  setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  );
                                },
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildPasswordChecklist(
                            hasMinLength: hasMinLength,
                            hasLetterAndDigit: hasLetterAndDigit,
                            passwordsMatch: passwordsMatch,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildTermsRow(),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            foregroundColor: AppColors.background,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _handleSubmit,
                          child: Text(
                            _isSignUp ? 'Create Account' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            const Expanded(
                              child: Divider(color: AppColors.border),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Text(
                                'OR',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const Expanded(
                              child: Divider(color: AppColors.border),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: _handleGoogleSignIn,
                          icon: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 28,
                          ),
                          label: const Text(
                            'Continue with Google',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            minimumSize: const Size.fromHeight(48),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: widget.store.enterDemoSession,
                          icon: const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.amber,
                          ),
                          label: const Text('Continue with Demo Session'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Center(
                          child: TextButton(
                            onPressed: () => _switchMode(!_isSignUp),
                            child: Text(
                              _isSignUp
                                  ? 'Already have an account? Sign In'
                                  : 'New to Steadfast? Create an account',
                              style: const TextStyle(
                                color: AppColors.emeraldBright,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Milestone 1 uses local in-memory authentication. '
                    'Validation checks are logged without storing raw passwords.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.emeraldBright, AppColors.emerald],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.emerald.withValues(alpha: 0.35),
                blurRadius: 24,
              ),
            ],
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: AppColors.background,
            size: 30,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'STEADFAST',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.2,
            color: AppColors.emeraldBright,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Daily discipline, honestly tracked.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTabButton(
              label: 'Sign In',
              selected: !_isSignUp,
              onTap: () => _switchMode(false),
            ),
          ),
          Expanded(
            child: _ModeTabButton(
              label: 'Sign Up',
              selected: _isSignUp,
              onTap: () => _switchMode(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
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

  Widget _buildFaithPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                value: _selectedFaith,
                isExpanded: true,
                dropdownColor: AppColors.surfaceElevated,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
                items: FaithTradition.values.map((tradition) {
                  return DropdownMenuItem<FaithTradition>(
                    value: tradition,
                    child: Text(tradition.label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedFaith = value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordChecklist({
    required bool hasMinLength,
    required bool hasLetterAndDigit,
    required bool passwordsMatch,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ValidationRuleRow(label: 'At least 8 characters', met: hasMinLength),
          const SizedBox(height: 6),
          _ValidationRuleRow(
            label: 'Includes letters and numbers',
            met: hasLetterAndDigit,
          ),
          const SizedBox(height: 6),
          _ValidationRuleRow(label: 'Passwords match', met: passwordsMatch),
        ],
      ),
    );
  }

  Widget _buildTermsRow() {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          _acceptedTerms = !_acceptedTerms;
          if (_errorMessage != null) _errorMessage = null;
        });
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: _acceptedTerms,
              activeColor: AppColors.emerald,
              checkColor: AppColors.background,
              side: const BorderSide(color: AppColors.textMuted, width: 1.5),
              onChanged: (v) {
                setState(() {
                  _acceptedTerms = v ?? false;
                  if (_errorMessage != null) _errorMessage = null;
                });
              },
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2),
              child: Text(
                'I agree to the 30-day check-in rules, 10-day missed-day lock policy, and terms of use.',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.emerald.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.emerald.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.emeraldBright : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _ValidationRuleRow extends StatelessWidget {
  const _ValidationRuleRow({required this.label, required this.met});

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
