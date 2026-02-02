import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:personal_profile/pages/profile_page.dart';
import 'package:personal_profile/theme/app_theme.dart';

void main() {
  // Capture errors and log to file for Release mode debugging
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    _logError('Flutter Error: ${details.exception}\nStack: ${details.stack}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    _logError('Platform Error: $error\nStack: $stack');
    return true;
  };

  runApp(const MyApp());
}

void _logError(String message) {
  try {
    final file = File('release_log.txt');
    file.writeAsStringSync('${DateTime.now()}: $message\n\n', mode: FileMode.append);
  } catch (e) {
    // Ignore file write errors
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '名片展示(自定义文字)',
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.trackpad,
        },
      ),
      theme: AppTheme.themeData,
      home: const ProfilePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
