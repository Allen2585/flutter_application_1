import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.initTask,
    this.minDisplayDuration = const Duration(milliseconds: 1400),
  });

  final Widget child;
  final Future<void> Function()? initTask;
  final Duration minDisplayDuration;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final timer = Future<void>.delayed(widget.minDisplayDuration);
    try {
      if (widget.initTask != null) {
        await Future.wait([
          widget.initTask!().timeout(const Duration(seconds: 6)),
          timer,
        ]);
      } else {
        await timer;
      }
    } catch (e) {
      debugPrint('Startup init warning: $e');
      await timer;
    }

    if (!mounted) return;
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return widget.child;
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/steadfast_logo.png',
                  width: 170,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),
                const Text(
                  'by LightStudio',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    letterSpacing: 1.2,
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
