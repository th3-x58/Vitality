import 'package:flutter/services.dart';

class TimerNotificationService {
  static const _channel = MethodChannel('com.vitality.app/timer_notifications');

  Future<void> requestPermission() async {
    try {
      await _channel.invokeMethod<bool>('requestPermission');
    } catch (_) {
      // Safe no-op on unit tests or non-Android hosts
    }
  }

  Future<void> showTimerNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _channel.invokeMethod<bool>('showTimerNotification', {
        'title': title,
        'body': body,
      });
    } catch (_) {}
  }

  Future<void> cancelTimerNotification() async {
    try {
      await _channel.invokeMethod<bool>('cancelTimerNotification');
    } catch (_) {}
  }

  Future<void> shareText({
    required String text,
    String subject = 'Vyayam Fitness Backup',
  }) async {
    try {
      await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': subject,
      });
    } catch (_) {}
  }
}
