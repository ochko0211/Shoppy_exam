import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/login_screen.dart';
import 'package:shop_app/notification.dart';
import 'package:shop_app/providers/globalProvider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessage().initNotification();
  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final provider = Global_provider();
        provider.init();
        return provider;
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: false),
      home: SafeArea(child: LoginPage()),
    );
  }
}
