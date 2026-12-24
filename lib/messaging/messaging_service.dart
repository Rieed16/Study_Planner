import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

/// Service Firebase Cloud Messaging (FCM) untuk izin notifikasi, token, dan pesan foreground.
class MessagingService {
  // ignore: prefer_initializing_formals
  MessagingService({FirebaseMessaging? messaging}) : _messaging = messaging;

  final FirebaseMessaging? _messaging;

  FirebaseMessaging get _fcm => _messaging ?? FirebaseMessaging.instance;

  Future<void> initialize(
    GlobalKey<ScaffoldMessengerState> messengerKey, {
    void Function(String token)? onTokenRefresh,
  }) async {
    try {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await getToken();
      if (token != null) {
        debugPrint('FCM Device Token: $token');
      }

      if (onTokenRefresh != null) {
        _fcm.onTokenRefresh.listen(onTokenRefresh);
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ?? 'Pengingat StudyPlanner';
        final body = message.notification?.body ?? 'Ada pembaruan baru.';
        messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text('$title: $body'),
            duration: const Duration(seconds: 4),
          ),
        );
      });
    } catch (e) {
      debugPrint('MessagingService init skipped: $e');
    }
  }

  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      debugPrint('Gagal mengambil FCM token: $e');
      return null;
    }
  }
}
