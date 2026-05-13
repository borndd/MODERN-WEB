import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local notifications wrapper.
///
/// Used today for in-app premium-styled status notifications (e.g.
/// «Заказ принят», «Заказ собран»). When the backend ships FCM:
/// pipe firebase_messaging payloads through [show] to render them
/// with the same copy/UX, and call [PushService.registerDevice]
/// once the backend exposes POST /devices.
class PushService {
  PushService({
    required this.plugin,
    required this.onTap,
  });

  final FlutterLocalNotificationsPlugin plugin;
  final void Function(PushPayload payload) onTap;

  static const _orderChannelId = 'orders';
  static const _orderChannelName = 'Заказы';
  static const _orderChannelDescription =
      'Уведомления о статусе ваших заказов';

  bool _initialised = false;

  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _handleResponse,
    );

    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _orderChannelId,
        _orderChannelName,
        description: _orderChannelDescription,
        importance: Importance.high,
      ),
    );
    await android?.requestNotificationsPermission();
  }

  Future<void> showOrderEvent({
    required int orderId,
    required String title,
    required String body,
  }) async {
    final id = orderId.hashCode & 0x7fffffff;
    await plugin.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _orderChannelId,
          _orderChannelName,
          channelDescription: _orderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(''),
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(
          PushPayload(type: 'order', orderId: orderId).toJson()),
    );
  }

  void _handleResponse(NotificationResponse response) {
    final raw = response.payload;
    if (raw == null || raw.isEmpty) return;
    try {
      final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      onTap(PushPayload.fromJson(json));
    } catch (e) {
      debugPrint('PushService: bad payload $raw ($e)');
    }
  }

  /// TODO(backend): wire this to POST /devices once FCM is enabled.
  /// Should send {token, platform, app_version} to the API.
  Future<void> registerDevice(String token) async {}
}

class PushPayload {
  final String type;
  final int? orderId;

  const PushPayload({required this.type, this.orderId});

  Map<String, dynamic> toJson() => {
        'type': type,
        if (orderId != null) 'order_id': orderId,
      };

  factory PushPayload.fromJson(Map<String, dynamic> json) => PushPayload(
        type: json['type'] as String? ?? 'unknown',
        orderId: json['order_id'] as int?,
      );
}

/// Holds a router-aware navigation callback. The router file populates
/// [onTap] at build time so the service can navigate without a hard
/// dependency on go_router.
class PushNavCallbacks {
  void Function(PushPayload payload)? onTap;
}

final pushNavCallbacksProvider = Provider<PushNavCallbacks>((ref) {
  return PushNavCallbacks();
});

final pushServiceProvider = Provider<PushService>((ref) {
  final nav = ref.read(pushNavCallbacksProvider);
  return PushService(
    plugin: FlutterLocalNotificationsPlugin(),
    onTap: (payload) => nav.onTap?.call(payload),
  );
});
