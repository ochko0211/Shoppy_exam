import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

class FirebaseMessage {
  final firebaseMessaging = FirebaseMessaging.instance;

  Future<void> initNotification() async {
    await firebaseMessaging.requestPermission();
    final FCMToken = await firebaseMessaging.getToken();
    debugPrint('Token: $FCMToken');
    FirebaseMessaging.instance.getInitialMessage().then(handleNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(handleNotification);
  }

  void handleNotification(RemoteMessage? message) {
    if (message == null) return;
    debugPrint('title: ${message.notification?.title.toString()}');
    debugPrint('body: ${message.notification?.body.toString()}');
  }
}
