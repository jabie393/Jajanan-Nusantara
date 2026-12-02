import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/snack_controller.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  runApp(const JajananNusantaraApp());
}

/// Root widget for the Jajanan Nusantara offline-first encyclopedia app.
class JajananNusantaraApp extends StatefulWidget {
  const JajananNusantaraApp({
    super.key,
    this.controller,
  });

  final SnackController? controller;

  @override
  State<JajananNusantaraApp> createState() => _JajananNusantaraAppState();
}

class _JajananNusantaraAppState extends State<JajananNusantaraApp> {
  late final SnackController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? SnackController();
    _controller.initialize();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jajanan Nusantara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildLightTheme(),
      home: WelcomeScreen(controller: _controller),
    );
  }
}
