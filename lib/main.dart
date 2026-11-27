import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';
import 'state/decision_flow.dart';
import 'state/history_state.dart';
import 'state/nav_state.dart';
import 'storage/history_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // EenieMeenie is designed for portrait phones only.
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  // Light status-bar icons, readable on the dark purple header.
  SystemChrome.setSystemUIOverlayStyle(_overlayStyle);

  _registerFontLicenses();

  runApp(const EenieMeenieApp());
}

/// Chango and ABeeZee are bundled under the SIL Open Font License, which asks
/// for the licence text to ship with the app. Registering it here makes it
/// appear in Flutter's built-in licence page (showLicensePage).
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final font in const ['Chango', 'ABeeZee']) {
      final text = await rootBundle.loadString('assets/fonts/OFL-$font.txt');
      yield LicenseEntryWithLineBreaks([font], text);
    }
  });
}

const SystemUiOverlayStyle _overlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light, // Android: white icons
  statusBarBrightness: Brightness.dark, // iOS equivalent, kept for completeness
);

class EenieMeenieApp extends StatelessWidget {
  /// [historyStore] and [showSplash] are only changed in tests.
  const EenieMeenieApp({super.key, this.historyStore, this.showSplash = true});

  final HistoryStore? historyStore;

  /// Shows the static start screen (then Home). Tests turn it off to start on Home.
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DecisionFlow()),
        ChangeNotifierProvider(create: (_) => NavState()),
        ChangeNotifierProvider(create: (_) => HistoryState(historyStore ?? SharedPrefsHistoryStore())..load()),
      ],
      child: MaterialApp(
        title: 'EenieMeenie',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // Re-applies the light status bar on every screen, even if a widget
        // further down tries to change it.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: _overlayStyle,
          child: child!,
        ),
        home: showSplash ? const SplashScreen() : const HomeShell(),
      ),
    );
  }
}
