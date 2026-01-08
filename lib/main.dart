import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/form/presentation/widgets/form_widgets.dart';
import 'features/home/presentation/home.dart';
import 'features/loginscreen/domain/repositories/login_repository.dart';
import 'features/loginscreen/presentation/bloc/login_bloc.dart';
import 'features/loginscreen/presentation/screens/loginscreen.dart';

import 'features/verifyphonescreen/presentation/screens/phone_no_form.dart';
import 'features/welcome/presentation/screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations to prevent layout issues
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Enhanced system UI overlay style for better text rendering
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Force font preloading to prevent glyph atlas issues
  await _preloadFonts();

  SharedPreferences prefs = await SharedPreferences.getInstance();

  String? jwt = prefs.getString('jwt');
  String? token = prefs.getString('token');
  int? userId = prefs.getInt('user_id');
  int? hospitalId = prefs.getInt('hospital_id');

  runApp(MyApp(
    isLoggedIn: jwt != null && token != null,
  ));
}

// Function to preload fonts and prevent glyph atlas issues
Future<void> _preloadFonts() async {
  try {
    // Force text rendering initialization
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz !@#\$%^&*()_+-=[]{}|;:,.<>?',
        style: TextStyle(fontSize: 16),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(Canvas(PictureRecorder()), Offset.zero);
  } catch (e) {
    print('Font preloading error: $e');
  }
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final LoginRepository loginRepository = LoginRepository();

  MyApp({required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginBloc>(
          create: (context) => LoginBloc(loginRepository: loginRepository),
        ),
        // Add other BlocProviders here if needed
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // Add scroll behavior configuration for better text rendering
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          physics: const ClampingScrollPhysics(),
        ),

        // Enhanced theme configuration for better text rendering
        theme: ThemeData(
          textTheme: GoogleFonts.robotoTextTheme(),
          primaryColor: const Color(0xff02576D),
          primarySwatch: Colors.blue,

          // Improved text theme for consistent rendering across devices
          // textTheme: const TextTheme(
          //   displayLarge: TextStyle(
          //     fontSize: 32,
          //     fontWeight: FontWeight.bold,
          //     letterSpacing: -0.5,
          //   ),
          //   displayMedium: TextStyle(
          //     fontSize: 28,
          //     fontWeight: FontWeight.bold,
          //     letterSpacing: -0.5,
          //   ),
          //   displaySmall: TextStyle(
          //     fontSize: 24,
          //     fontWeight: FontWeight.bold,
          //     letterSpacing: 0,
          //   ),
          //   headlineLarge: TextStyle(
          //     fontSize: 22,
          //     fontWeight: FontWeight.w600,
          //     letterSpacing: 0,
          //   ),
          //   headlineMedium: TextStyle(
          //     fontSize: 20,
          //     fontWeight: FontWeight.w600,
          //     letterSpacing: 0,
          //   ),
          //   headlineSmall: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.w600,
          //     letterSpacing: 0,
          //   ),
          //   titleLarge: TextStyle(
          //     fontSize: 16,
          //     fontWeight: FontWeight.w600,
          //     letterSpacing: 0.15,
          //   ),
          //   titleMedium: TextStyle(
          //     fontSize: 14,
          //     fontWeight: FontWeight.w500,
          //     letterSpacing: 0.15,
          //   ),
          //   titleSmall: TextStyle(
          //     fontSize: 12,
          //     fontWeight: FontWeight.w500,
          //     letterSpacing: 0.1,
          //   ),
          //   bodyLarge: TextStyle(
          //     fontSize: 16,
          //     fontWeight: FontWeight.w400,
          //     letterSpacing: 0.5,
          //   ),
          //   bodyMedium: TextStyle(
          //     fontSize: 14,
          //     fontWeight: FontWeight.w400,
          //     letterSpacing: 0.25,
          //   ),
          //   bodySmall: TextStyle(
          //     fontSize: 12,
          //     fontWeight: FontWeight.w400,
          //     letterSpacing: 0.4,
          //   ),
          //   labelLarge: TextStyle(
          //     fontSize: 14,
          //     fontWeight: FontWeight.w500,
          //     letterSpacing: 0.1,
          //   ),
          //   labelMedium: TextStyle(
          //     fontSize: 12,
          //     fontWeight: FontWeight.w500,
          //     letterSpacing: 0.5,
          //   ),
          //   labelSmall: TextStyle(
          //     fontSize: 10,
          //     fontWeight: FontWeight.w500,
          //     letterSpacing: 0.5,
          //   ),
          // ),

          // Enhanced input decoration theme
          inputDecorationTheme: InputDecorationTheme(
            filled: false,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xff02576D),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            hintStyle: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade500,
            ),
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff02576D),
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
          ),

          // Material 3 design system
          useMaterial3: true,
        ),

        // Enhanced builder to handle text scaling and rendering issues
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // Prevent text scaling issues
              textScaler: TextScaler.noScaling,
            ),
            child: child!,
          );
        },

        routes: {
          '/login': (context) => LoginScreen(),
          '/home': (context) => HomeScreen(),
          '/welcome': (context) => const WelcomeScreen(),
          '/phone': (context) => const PhoneFormScreen(),
          '/form': (context) => FormFillScreen(formData: {}),
        },

        home: LoginScreen(),
      ),
    );
  }
}