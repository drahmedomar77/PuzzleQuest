import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'store.dart';

/// تذكير يومي اختياري بإشعار محلي على الجهاز (بلا إنترنت وبلا إرسال أي بيانات).
/// يُعاد جدولته عند كل فتح للتطبيق، فيصل الإشعار بعد 24 ساعة من آخر استخدام،
/// ومن يلعب يومياً لا يزعجه التذكير.
class Reminder {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static const int _id = 17;
  static const String _icon = '@drawable/ic_stat_lamaa';

  static Future<bool> _init() async {
    if (_ready) return true;
    try {
      await _plugin.initialize(const InitializationSettings(
          android: AndroidInitializationSettings(_icon)));
      _ready = true;
    } catch (e) {
      debugPrint('reminder init failed: $e');
    }
    return _ready;
  }

  static Future<void> _schedule() async {
    await _plugin.periodicallyShow(
      _id,
      'لمعة ✨',
      'تحدي اليوم بانتظارك! لغز جديد يشعل تفكيرك ويحافظ على سلسلة أيامك 🔥',
      RepeatInterval.daily,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'التذكير اليومي',
          channelDescription: 'تذكير لطيف بتحدي اليوم',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: _icon,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// يطلب إذن الإشعارات ويفعّل التذكير. يعيد false إن رُفض الإذن أو تعذّر التفعيل.
  static Future<bool> enable() async {
    if (!await _init()) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return false;
      await _schedule();
      await Store.setReminder(true);
      return true;
    } catch (e) {
      debugPrint('reminder enable failed: $e');
      return false;
    }
  }

  static Future<void> disable() async {
    try {
      if (await _init()) await _plugin.cancel(_id);
    } catch (e) {
      debugPrint('reminder disable failed: $e');
    }
    await Store.setReminder(false);
  }

  /// عند فتح التطبيق: إن كان التذكير مفعّلاً نعيد جدولته ليصل بعد 24 ساعة من الآن.
  static Future<void> syncOnLaunch() async {
    if (!Store.reminderOn) return;
    if (!await _init()) return;
    try {
      await _schedule();
    } catch (e) {
      debugPrint('reminder sync failed: $e');
    }
  }
}
