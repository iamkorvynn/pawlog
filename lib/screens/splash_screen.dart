import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/paw_illustrations.dart';
import 'app_shell.dart';
import 'onboarding_screen.dart';

/// Animated splash screen: paw mark draws in, wordmark letters stagger, then
/// auto-advances to onboarding (first run only) or the main app shell.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.autoAdvance = true});

  final bool autoAdvance;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const String _wordmark = 'PawLog';
  late final AnimationController _controller;
  Timer? _advanceTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _controller.value = 1.0;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }

    if (widget.autoAdvance && _advanceTimer == null) {
      final wait = reduce
          ? const Duration(milliseconds: 150)
          : const Duration(milliseconds: 1450);
      _advanceTimer = Timer(wait, _proceed);
    }
  }

  Future<void> _proceed() async {
    if (!mounted || _navigated) return;
    final controller = PawLogScope.of(context);
    if (!controller.isLoaded) {
      await controller.initialized;
    }
    if (!mounted || _navigated) return;
    _navigated = true;

    final next = controller.preferences.onboardingCompleted
        ? const AppShell()
        : const OnboardingScreen();

    Navigator.of(context).pushReplacement(
      PawPageRoute(builder: (_) => next, slideFromBottom: true),
    );
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? PawColors.darkBg : PawColors.cream;
    final wordColor = isDark ? PawColors.cream : PawColors.navy;
    final taglineColor = isDark ? PawColors.apricot : PawColors.navy;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final pawProgress = (_controller.value / 0.65).clamp(0.0, 1.0);
              final tagT = ((_controller.value - 0.62) / 0.35).clamp(0.0, 1.0);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PawMark(
                    size: 112,
                    color: PawColors.coral,
                    accentColor: PawColors.apricot,
                    progress: pawProgress,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(_wordmark.length, (i) {
                      final start = 0.28 + i * 0.06;
                      final t = ((_controller.value - start) / 0.28).clamp(0.0, 1.0);
                      final curved = Curves.easeOutCubic.transform(t);
                      return Opacity(
                        opacity: curved,
                        child: Transform.translate(
                          offset: Offset(0, (1 - curved) * 14),
                          child: Text(
                            _wordmark[i],
                            style: TextStyle(
                              fontFamily: 'BricolageGrotesque',
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: wordColor,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Opacity(
                    opacity: Curves.easeOut.transform(tagT),
                    child: Transform.translate(
                      offset: Offset(0, (1 - tagT) * 6),
                      child: Text(
                        'Care, logged.',
                        style: TextStyle(
                          fontFamily: 'PublicSans',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                          color: taglineColor,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
