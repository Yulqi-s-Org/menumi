import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/meal_plan.dart';

/// Layanan pengingat lokal untuk jadwal makan harian.
/// Seluruh operasi bersifat best-effort agar aman di unit test & platform non-Android.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'menumi_meal_reminders';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (_) {
      // Abaikan pada environment tanpa plugin platform (mis. widget test).
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();
    if (!_initialized) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  int _idFor(String mealPlanId) => mealPlanId.hashCode & 0x7fffffff;

  Future<void> scheduleMealReminder(MealPlan plan) async {
    await init();
    if (!_initialized) return;

    final timeParts = plan.effectiveTime.replaceAll('.', ':').split(':');
    final hour = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 12 : 12;
    final minute = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;

    final mealDateTime = DateTime(
      plan.date.year,
      plan.date.month,
      plan.date.day,
      hour.clamp(0, 23),
      minute.clamp(0, 59),
    );
    final now = DateTime.now();
    var notifyAt = mealDateTime.subtract(const Duration(minutes: 30));
    if (notifyAt.isBefore(now)) {
      if (mealDateTime.isAfter(now)) {
        notifyAt = mealDateTime;
      } else {
        return;
      }
    }

    try {
      final l10n = AppLocalizations.current;
      final scheduled = tz.TZDateTime.from(notifyAt, tz.local);
      final title = l10n.notificationMealTitle(l10n.mealTypeLabel(plan.mealType));
      final menuTitle = plan.recipe?.title ?? l10n.notificationDefaultMenuTitle;
      final body = l10n.notificationMealBody(plan.effectiveTime, menuTitle);

      await _plugin.zonedSchedule(
        _idFor(plan.id),
        title,
        body,
        scheduled,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            l10n.notificationChannelName,
            channelDescription: l10n.notificationChannelDescription,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Abaikan bila izin notifikasi ditolak atau platform tidak mendukung.
    }
  }

  Future<void> cancelMealReminder(String mealPlanId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(_idFor(mealPlanId));
    } catch (_) {}
  }

  Future<void> syncMealReminders(List<MealPlan> plans) async {
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      for (final plan in plans) {
        await scheduleMealReminder(plan);
      }
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
