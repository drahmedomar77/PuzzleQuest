import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'achievements.dart';
import 'achievements_screen.dart';
import 'ads.dart';
import 'home_screen.dart';
import 'reminder.dart';
import 'settings_screen.dart';
import 'store.dart';
import 'widgets.dart';

/// الهيكل الرئيسي: ثلاثة تبويبات (الرئيسية، إنجازاتي، الإعدادات) وشريط تنقل سفلي،
/// مع بانر إعلاني واحد فوق الشريط بدل بانر لكل تبويب.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    Store.tick.addListener(Achievements.check);
    // فحص أولي يمنح الإنجازات المستحقة لمن لعب قبل هذا التحديث
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Achievements.check();
      _askReminder();
    });
  }

  /// نسأل مرة واحدة فقط، عند الفتح الثاني فأكثر، إن كان يرغب بتذكير يومي.
  Future<void> _askReminder() async {
    if (Store.reminderAsked || Store.reminderOn || Store.launches < 2) return;
    await Store.setReminderAsked();
    if (!mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('تذكير يومي؟'),
        content: const Text(
            'هل تريد إشعاراً لطيفاً يذكّرك بتحدي اليوم إذا غبت عن التطبيق؟\n'
            'يمكنك إيقافه في أي وقت من الإعدادات.',
            style: TextStyle(height: 1.6)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('لاحقاً')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('نعم، ذكّرني')),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await Reminder.enable();
    if (!ok && mounted) {
      showSnack(context, 'لم يتم تفعيل التذكير. تأكد من السماح بالإشعارات');
    }
  }

  @override
  void dispose() {
    Store.tick.removeListener(Achievements.check);
    super.dispose();
  }

  Future<void> _onBack() async {
    if (_tab != 0) {
      setState(() => _tab = 0);
      return;
    }
    final exit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('هل تريد الخروج؟'),
        content: const Text('تقدمك محفوظ على جهازك.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('البقاء')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('خروج')),
        ],
      ),
    );
    if (exit == true) SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgBottom,
      body: IndexedStack(
        index: _tab,
        children: const [
          HomeScreen(),
          AchievementsScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdWidget(),
          NavigationBar(
            backgroundColor: kBgBottom,
            indicatorColor: kGold.withValues(alpha: 0.25),
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'الرئيسية'),
              NavigationDestination(
                  icon: Icon(Icons.emoji_events_outlined),
                  selectedIcon: Icon(Icons.emoji_events),
                  label: 'إنجازاتي'),
              NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'الإعدادات'),
            ],
          ),
        ],
      ),
    );
  }
}
