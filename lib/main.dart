import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'models/app_user.dart';
import 'services/user_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GeoMemoApp());
}

class GeoMemoApp extends StatelessWidget {
  const GeoMemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      // Antes de iniciar sesión esto emite null y usamos tema oscuro por defecto.
      // Una vez el usuario tiene sesión, se respeta su preferencia guardada.
      stream: UserService().watchCurrentUser(),
      builder: (context, snapshot) {
        final themeMode = snapshot.data?.themeMode ?? 'dark';

        return MaterialApp(
          title: 'GeoMemo',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.light(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          ),
          darkTheme: ThemeData.dark(),
          themeMode: themeMode == 'light' ? ThemeMode.light : ThemeMode.dark,
          home: const SplashScreen(),
        );
      },
    );
  }
}