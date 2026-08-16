import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notifications locales pour informer l'utilisateur des changements
/// de statut de ses demandes de collecte ou signalements.
/// (Peut être étendu avec Firebase Cloud Messaging pour du push distant
/// si l'application est connectée à un backend.)
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialiser() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const linuxInit = LinuxInitializationSettings(defaultActionName: 'Ouvrir');
    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
      linux: linuxInit,
    );
    await _plugin.initialize(settings);
  }

  Future<void> afficherNotification({
    required String titre,
    required String corps,
    int id = 0,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'ecodechets_canal',
      'EcoDéchets',
      channelDescription: 'Notifications de collecte et signalements',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(id, titre, corps, details);
  }
}
