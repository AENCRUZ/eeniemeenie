import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/widget_gallery_screen.dart';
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
  const EenieMeenieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EenieMeenie',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Re-applies the light status bar on every screen, even if a widget
      // further down tries to change it.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle,
        child: child!,
      ),
      // TEMPORARY: replaced by the real Home screen in build step 4.
      home: const WidgetGalleryScreen(),
    );
  }
}
