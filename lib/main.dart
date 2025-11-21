import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/appointment_service.dart';
import 'services/record_service.dart';
import 'services/vital_service.dart';
import 'providers/theme_provider.dart';
import 'models/user_model.dart';
import 'screens/wrapper.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<UserService>(create: (_) => UserService()),
        Provider<AppointmentService>(create: (_) => AppointmentService()),
        Provider<RecordService>(create: (_) => RecordService()),
        Provider<VitalService>(create: (_) => VitalService()),
        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        StreamProvider<UserModel?>(
          create: (context) => context.read<AuthService>().user,
          initialData: null,
          catchError: (_, __) => null,
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'CareSync',
            themeMode: themeProvider.themeMode,
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            home: const Wrapper(),
          );
        },
      ),
    );
  }
}
