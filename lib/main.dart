import 'package:flutter/material.dart';

import 'achievements.dart';
import 'ads.dart';
import 'main_shell.dart';
import 'reminder.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  runApp(const LamaaApp());
  // بعد أول إطار حتى تتوفر الواجهة لنافذة الموافقة، ولا ننتظره حتى لا نؤخر فتح التطبيق
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Ads.init();
    Reminder.syncOnLaunch();
  });
}

class LamaaApp extends StatelessWidget {
  const LamaaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'لمعة',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootMessengerKey,
      locale: const Locale('ar'),
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB300),
          brightness: Brightness.dark,
        ),
      ),
      // واجهة من اليمين إلى اليسار
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const MainShell(),
    );
  }
}
