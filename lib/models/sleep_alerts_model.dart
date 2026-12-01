import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sleep_log_model.dart';
import 'sleep_notification_plan.dart';

class SleepAlertsModel {
  static const _channel = MethodChannel('sleep_schedule');

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<Map<String, bool>> status() async {
    if (!supported) return {};
    return await _channel.invokeMapMethod<String, bool>('status') ?? {};
  }

  Future<void> requestNotifications() =>
      _channel.invokeMethod<void>('notifications');

  Future<void> requestExactAlarms() => _channel.invokeMethod<void>('exact');

  Future<void> schedule(List<SleepNotificationPlan> plans, int? goal) async {
    if (!supported) return;
    await _channel.invokeMethod<void>(
      'schedule',
      jsonEncode([
        for (final plan in plans)
          {
            'id': plan.id,
            'kind': plan.kind.name,
            'weekday': plan.scheduledFor.weekday,
            'hour': plan.scheduledFor.hour,
            'minute': plan.scheduledFor.minute,
            'goal': goal ?? 0,
          },
      ]),
    );
  }

  Future<void> updateLogs(List<SleepLog> logs) async {
    if (!supported) return;
    await _channel.invokeMethod<void>(
      'logs',
      jsonEncode([
        for (final log in logs)
          {
            'id': log.id,
            'start': log.bedtime.millisecondsSinceEpoch,
            'end': log.wakeUpTime.millisecondsSinceEpoch,
          },
      ]),
    );
  }

  Future<void> removeLog(String id) async {
    if (!supported) return;
    await _channel.invokeMethod<void>('removeLog', id);
  }
}
