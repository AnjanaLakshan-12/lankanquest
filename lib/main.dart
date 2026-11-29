import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';
import 'state/auth_provider.dart';
import 'pages/auth/auth_gateway.dart';
import 'config/firebase_options.dart';
import 'services/discovery_content_service.dart';
import 'components/common/app_startup.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AppStartup(
      initialize: () async {
        try {
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
        } catch (e) {
          debugPrint('Firebase initialization notice: $e');
          if (Firebase.apps.isEmpty) {
            try {
              await Firebase.initializeApp();
            } catch (_) {}
          }
        }
      },
      child: const LankaQuestApp(),
    ),
  );
}

class LankaQuestApp extends StatelessWidget {
  const LankaQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider.value(value: DiscoveryContentService.instance),
      ],
      child: MaterialApp(
        title: 'LankaQuest',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.periwinkleMintTheme,
        themeMode: ThemeMode.light,
        home: const AuthGateway(),
      ),
    );
  }
}
