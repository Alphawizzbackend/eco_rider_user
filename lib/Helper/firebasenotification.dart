
import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Runs in its own isolate, so it has to be a top-level function.
@pragma('vm:entry-point')
Future<void> handleBackgroundMessageing(RemoteMessage msg) async {}

class NotificationClass{
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;


  initNotification() async {

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessageing);
    try{
      await _firebaseMessaging.requestPermission();
      await _firebaseMessaging.getToken();
    } catch (_) {
      // No network / Play services: notifications are set up again on next start.
    }

    await initPushNotification();
  }
//user ka code background and terminate mode ke liye hai,


// neche ka code notification screen me navigate hone ke liye hai
  Future<void> initPushNotification() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
      alert: true,
      sound: true,
      badge: true,


    );
    FirebaseMessaging.instance.getInitialMessage().then(handleMessage)  ;
    FirebaseMessaging.onMessageOpenedApp.listen(handleMessage)  ;

    // iOS shows foreground notifications itself (options above).
    if (!Platform.isAndroid) return;
    await _localNotificationplugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/notiicon'),
      ),
    );

    FirebaseMessaging.onMessage.listen((msgg){

      final notificationnn=msgg.notification;
      if(notificationnn==null)
      {
        return;
      }
      else{

        _localNotificationplugin.show(notificationnn.hashCode, notificationnn.title, notificationnn.body,
          NotificationDetails(

              android: AndroidNotificationDetails(

                  _androidChannel.id,
                  _androidChannel.name,
                  channelDescription: _androidChannel.description,
                  icon: '@drawable/notiicon',
                  // sound:RawResourceAndroidNotificationSound('soundnotification'),
                  // priority: Priority.high,
                  playSound: true,

                  importance: Importance.max



              )
          ),
          payload: jsonEncode(notificationnn.toMap()),





        );

      }



    });

  }

  void handleMessage(RemoteMessage ?msg){

    if(msg==null){

      return;
    }
    else{
      // navigatorKey.currentState?.pushReplacement(MaterialPageRoute(builder: (context) => Notifinationn(),));

    }
  }




// for for ground msg not enough firebase messaging we need flutter local notification


  final _androidChannel = const AndroidNotificationChannel(
    'default_notification_channel_id 2', 'high Notification',
    description: 'this is channel use for notification',
    importance: Importance.defaultImportance,

  );

  final _localNotificationplugin = FlutterLocalNotificationsPlugin();

}




