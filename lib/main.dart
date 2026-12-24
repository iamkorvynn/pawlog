import 'package:material_ui/material_ui.dart';

import 'data/pawlog_database.dart';
import 'data/pawlog_repository.dart';
import 'screens/splash_screen.dart';
import 'state/pawlog_controller.dart';
import 'theme/pawlog_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = PawLogDatabase.persistent();
  final repository = PawLogRepository(database);
  final controller = PawLogController(repository);
  runApp(PawLogApp(controller: controller));
}

/// Root widget for PawLog.
class PawLogApp extends StatelessWidget {
  const PawLogApp({
    super.key,
    required this.controller,
    this.home,
  });

  final PawLogController controller;
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return PawLogScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'PawLog',
            debugShowCheckedModeBanner: false,
            theme: PawTheme.light(),
            darkTheme: PawTheme.dark(),
            themeMode: controller.themeMode,
            builder: (context, child) {
              final prefs = controller.preferences;
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  disableAnimations:
                      media.disableAnimations || prefs.reduceMotion,
                  textScaler: prefs.largeText
                      ? const TextScaler.linear(1.25)
                      : media.textScaler,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: home ?? const SplashScreen(),
          );
        },
      ),
    );
  }
}
