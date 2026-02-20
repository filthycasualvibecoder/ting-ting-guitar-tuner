import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'constants/colors.dart';
import 'providers/tuner_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/tuner_screen.dart';
import 'screens/tuning_standards_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode — guitar tuning UX is portrait-only
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Set system UI overlay style for the neumorphic look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: NeuColors.background,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const TingTingGuitarTunerApp());
}

class TingTingGuitarTunerApp extends StatelessWidget {
  const TingTingGuitarTunerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TunerProvider(),
      child: MaterialApp(
        title: 'Ting Ting Guitar Tuner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: NeuColors.background,
          fontFamily: 'System',
          colorScheme: ColorScheme.light(
            surface: NeuColors.background,
            primary: NeuColors.textPrimary,
          ),
        ),
        home: const AppEntry(),
        routes: {
          '/tuning-standards': (context) => const TuningStandardsScreen(),
        },
      ),
    );
  }
}

/// Entry widget that shows the splash screen first, then transitions to tuner.
/// Uses a Stack so the splash is always painted on top initially.
class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    // Dismiss splash after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Tuner is always underneath — it starts requesting mic permission
        // as soon as it mounts, but that's fine; the splash covers it.
        const TunerScreen(),

        // Splash on top, fades out after delay
        if (_showSplash)
          const SplashScreen(),
      ],
    );
  }
}
