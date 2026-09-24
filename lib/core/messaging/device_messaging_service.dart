import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../firebase/firebase_providers.dart';
import '../../features/sales_dashboard/presentation/pages/sale_detail_page.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
final rootNavigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

final deviceMessagingServiceProvider = Provider<DeviceMessagingService>((ref) {
  final service = DeviceMessagingService(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
    messaging: ref.watch(firebaseMessagingProvider),
  );

  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});

class DeviceMessagingService {
  DeviceMessagingService({
    required this.firebaseAuth,
    required this.firestore,
    required this.messaging,
  });

  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;
  final FirebaseMessaging messaging;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _messageOpenedSubscription;
  bool _initialized = false;

  Future<void> initialize() async {
    if (!_isSupportedPlatform) return;
    if (_initialized) return;
    _initialized = true;

    await _ignoreMessagingErrors(
      messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      ),
    );

    _tokenRefreshSubscription = messaging.onTokenRefresh.listen((token) {
      final userId = firebaseAuth.currentUser?.uid;
      if (userId == null) return;

      unawaited(_saveToken(userId: userId, token: token));
    });

    _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen(
      _showForegroundMessage,
    );
    _messageOpenedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _openMessage,
    );

    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openMessage(initialMessage);
      });
    }
  }

  Future<void> registerCurrentDeviceForUser(String userId) async {
    if (!_isSupportedPlatform) return;

    await initialize();

    final isAuthorized = await _requestPermission();
    if (!isAuthorized) return;

    final token = await _getToken();
    if (token == null) return;

    await _saveToken(userId: userId, token: token);
  }

  Future<void> unregisterCurrentDevice() async {
    if (!_isSupportedPlatform) return;

    final userId = firebaseAuth.currentUser?.uid;
    if (userId == null) return;

    final token = await _getToken();
    if (token == null) return;

    await _ignoreMessagingErrors(
      firestore
          .collection('users')
          .doc(userId)
          .collection('fcmTokens')
          .doc(_tokenDocumentId(token))
          .delete(),
    );
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
    await _foregroundMessageSubscription?.cancel();
    await _messageOpenedSubscription?.cancel();
  }

  void _showForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] as String?;
    final body = notification?.body ?? message.data['body'] as String?;
    final text = [
      if (title != null && title.isNotEmpty) title,
      if (body != null && body.isNotEmpty) body,
    ].join('\n');

    if (text.isEmpty) return;

    rootScaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
          action: _saleIdFrom(message) == null
              ? null
              : SnackBarAction(
                  label: 'View',
                  onPressed: () => _openMessage(message),
                ),
        ),
      );
  }

  void _openMessage(RemoteMessage message) {
    final saleId = _saleIdFrom(message);
    if (saleId == null) return;

    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    context.go(SaleDetailPage.location(saleId));
  }

  String? _saleIdFrom(RemoteMessage message) {
    if (message.data['type'] != 'purchase_created') return null;

    final saleId = message.data['saleId']?.toString().trim();
    if (saleId == null || saleId.isEmpty) return null;
    return saleId;
  }

  Future<bool> _requestPermission() async {
    try {
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('FCM permission error: $error\n$stackTrace');
      return false;
    } catch (error, stackTrace) {
      debugPrint('FCM permission error: $error\n$stackTrace');
      return false;
    }
  }

  Future<String?> _getToken() async {
    try {
      return await messaging.getToken();
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('FCM token error: $error\n$stackTrace');
      return null;
    } catch (error, stackTrace) {
      debugPrint('FCM token error: $error\n$stackTrace');
      return null;
    }
  }

  Future<void> _saveToken({
    required String userId,
    required String token,
  }) async {
    await _ignoreMessagingErrors(
      firestore
          .collection('users')
          .doc(userId)
          .collection('fcmTokens')
          .doc(_tokenDocumentId(token))
          .set({
            'token': token,
            'platform': _platformLabel,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true)),
    );
  }

  Future<void> _ignoreMessagingErrors(Future<void> operation) async {
    try {
      await operation;
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('FCM persistence error: $error\n$stackTrace');
    } catch (error, stackTrace) {
      debugPrint('FCM persistence error: $error\n$stackTrace');
    }
  }

  String get _platformLabel {
    if (kIsWeb) return 'web';

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  bool get _isSupportedPlatform {
    if (kIsWeb) return false;

    return switch (defaultTargetPlatform) {
      TargetPlatform.android => true,
      TargetPlatform.iOS ||
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => false,
    };
  }

  String _tokenDocumentId(String token) {
    return base64Url.encode(utf8.encode(token));
  }
}
