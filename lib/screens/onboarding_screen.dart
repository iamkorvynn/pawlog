import 'package:material_ui/material_ui.dart';

import '../state/pawlog_controller.dart';
import '../theme/pawlog_colors.dart';
import '../widgets/animated_primitives.dart';
import '../widgets/paw_illustrations.dart';
import '../widgets/phosphor_shim.dart';
import 'app_shell.dart';

/// 3-step progressive onboarding shown once on first run.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  double _pageOffset = 0.0;
  int _currentIndex = 0;

  static const _pages = [
    (
      title: 'Meet your pets',
      body:
          'Keep every dog, cat, bird, fish, or small companion in one warm, offline-first journal.',
      eyebrow: 'PROFILES',
    ),
    (
      title: 'Never miss care',
      body:
          'Schedule feeding, walks, grooming, medication, and treatments with gentle due badges and quick undo.',
      eyebrow: 'SCHEDULES',
    ),
    (
      title: 'Health, in one place',
      body:
          'Track weight and body condition, medication doses, meals, walks, '
          'training, documents, and costs from the care hub — all offline.',
      eyebrow: 'WELLNESS',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      if (_pageController.hasClients) {
        setState(() {
          _pageOffset = _pageController.page ?? 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await PawLogScope.of(context).completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PawPageRoute(builder: (_) => const AppShell(), slideFromBottom: true),
    );
  }

  void _next() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLast = _currentIndex == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const PawMark(size: 28, color: PawColors.coral),
                  const SizedBox(width: 8),
                  Text(
                    'PawLog',
                    style: textTheme.titleMedium?.copyWith(
                      fontFamily: 'BricolageGrotesque',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      onPressed: _finish,
                      child: const Text('Skip'),
                    ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  final delta = (index - _pageOffset).clamp(-1.0, 1.0);
                  final art = switch (index) {
                    0 => const OnboardingPetsArt(size: 224),
                    1 => const OnboardingChecklistArt(size: 224),
                    _ => const OnboardingHealthArt(size: 224),
                  };

                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Transform.translate(
                            offset: Offset(delta * 42, 0),
                            child: GentleFloat(child: art),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            page.eyebrow,
                            style: textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? PawColors.apricot
                                  : PawColors.coralDeep,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: textTheme.displayMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.body,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          if (index == 1) ...[
                            const SizedBox(height: 20),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: const [
                                _PreviewChip(label: 'Feeding'),
                                _PreviewChip(label: 'Walk'),
                                _PreviewChip(label: 'Medication'),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_pages.length, (i) {
                      final active = i == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.only(right: 8),
                        width: active ? 26 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? PawColors.coral
                              : (isDark
                                  ? PawColors.darkOutline
                                  : PawColors.sandDeep),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _next,
                    icon: PhosphorIcon(
                      isLast
                          ? PhosphorIconsBold.check
                          : PhosphorIconsBold.arrowRight,
                      size: 18,
                    ),
                    label: Text(isLast ? 'Get started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? PawColors.darkSurfaceHigh : PawColors.sand,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark ? PawColors.darkOutlineVariant : PawColors.navyOutline8,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'PublicSans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? PawColors.cream : PawColors.navy,
        ),
      ),
    );
  }
}
