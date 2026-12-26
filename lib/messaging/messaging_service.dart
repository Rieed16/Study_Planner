import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';

/// Handler top-level untuk pesan FCM saat aplikasi berada di background / terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('FCM background init skipped: $e');
  }
  debugPrint('FCM Background Message: ${message.messageId}');
}

/// Service Firebase Cloud Messaging (FCM) untuk izin notifikasi, token, dan pesan foreground/background.
class MessagingService {
  // ignore: prefer_initializing_formals
  MessagingService({FirebaseMessaging? messaging}) : _messaging = messaging;

  final FirebaseMessaging? _messaging;
  static Future<String?>? _inFlightToken;
  static String? _cachedToken;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;
  StreamSubscription<String>? _onTokenRefreshSub;

  FirebaseMessaging get _fcm => _messaging ?? FirebaseMessaging.instance;

  Future<void> initialize(
    GlobalKey<ScaffoldMessengerState> messengerKey, {
    void Function(String token)? onTokenRefresh,
    void Function(String token)? onTokenReady,
  }) async {
    // Daftarkan listener SEGERA agar pesan foreground tidak terlewat.
    try {
      await _onMessageSub?.cancel();
      _onMessageSub = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final title = message.notification?.title ??
            message.data['title']?.toString() ??
            'Pengingat StudyPlanner';
        final body = message.notification?.body ??
            message.data['body']?.toString() ??
            'Ada pembaruan baru.';
        debugPrint('FCM Foreground Message: $title - $body');
        messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('$title: $body'),
              duration: const Duration(seconds: 5),
            ),
          );
      });

      await _onOpenedAppSub?.cancel();
      _onOpenedAppSub =
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM Notification Opened: ${message.messageId}');
      });
    } catch (e) {
      debugPrint('FCM listener init skipped: $e');
    }

    // Minta izin notifikasi & ambil device token.
    try {
      final settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM Permission Status: ${settings.authorizationStatus}');

      final token = await getToken();
      if (token != null) {
        debugPrint('FCM Device Token: $token');
        onTokenReady?.call(token);
      }

      if (onTokenRefresh != null) {
        await _onTokenRefreshSub?.cancel();
        _onTokenRefreshSub = _fcm.onTokenRefresh.listen((newToken) {
          _cachedToken = newToken;
          debugPrint('FCM Token Refreshed: $newToken');
          onTokenRefresh(newToken);
        });
      }
    } catch (e) {
      debugPrint('MessagingService init skipped: $e');
    }
  }

  Future<String?> getToken() {
    if (_cachedToken != null) return Future.value(_cachedToken);
    if (_inFlightToken != null) return _inFlightToken!;

    final future = () async {
      try {
        final token = await _fcm.getToken();
        _cachedToken = token;
        return token;
      } catch (e) {
        debugPrint('Gagal mengambil FCM token: $e');
        return null;
      } finally {
        _inFlightToken = null;
      }
    }();

    _inFlightToken = future;
    return future;
  }
}
