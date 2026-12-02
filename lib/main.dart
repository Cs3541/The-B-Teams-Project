import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'dart:async';

import 'package:loading_animation_widget/loading_animation_widget.dart';

import 'views/main_navigation.dart';
import 'presenters/settings_presenter.dart';
import 'views/settings_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SleepAppTracker());
}

class SleepAppTracker extends StatefulWidget {
  const SleepAppTracker({super.key});

  @override
  State<SleepAppTracker> createState() => _SleepAppTrackerState();
}

class _SleepAppTrackerState extends State<SleepAppTracker> {
  final _settings = SettingsPresenter();

  @override
  void initState() {
    super.initState();
    _settings.load().catchError((Object _) {
      // Keep the default background if local preferences are unavailable.
    });
  }

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      presenter: _settings,
      child: ListenableBuilder(
        listenable: _settings,
        builder: (context, child) => MaterialApp(
          title: 'Sweet Dreams',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            
            scaffoldBackgroundColor: _settings.theme.backgroundColor,
            
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: _settings.theme.buttonBackground,
                foregroundColor: _settings.theme.textColor,
                ),
            ),
            
            textTheme: Theme.of(context).textTheme.apply(
              bodyColor: _settings.theme.textColor,
            ),

            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: _settings.theme.bottomBarBackground,
              selectedItemColor: _settings.theme.selectedIcon,
              unselectedItemColor: _settings.theme.unselectedIcon,
            ),

            appBarTheme: AppBarTheme(
              backgroundColor: _settings.theme.topBarBackground,
              titleTextStyle: TextStyle(
                color: _settings.theme.textColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                ),
            ),

            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: _settings.theme.boxBackground,
              prefixIconColor: _settings.theme.textColor,
              hintStyle: TextStyle(
                color: _settings.theme.textColor
              ),
              labelStyle: TextStyle(
                color: _settings.theme.textColor
              )
            ),

            canvasColor: _settings.theme.buttonBackground,

            iconTheme: IconThemeData(
              color: _settings.theme.textColor
            ), // Default enabled arrow color

            cardTheme: CardThemeData(
              color: _settings.theme.boxBackground,
            ),

            listTileTheme: ListTileThemeData(
              iconColor: _settings.theme.textColor,
              selectedColor: _settings.theme.textColor,
              textColor: _settings.theme.textColor,
            ),

            floatingActionButtonTheme: FloatingActionButtonThemeData(
              foregroundColor: _settings.theme.textColor,
              backgroundColor: _settings.theme.buttonBackground,
            ),

            dialogTheme: DialogThemeData(
              backgroundColor: _settings.theme.backgroundColor,
            ),

            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: _settings.theme.textColor,
              ),
            ),
            
            iconButtonTheme: IconButtonThemeData(
              style: IconButton.styleFrom(
                foregroundColor: _settings.theme.textColor,
                //backgroundColor: ,
              ),
            ),

            chipTheme: ChipThemeData(
              selectedColor: _settings.theme.topBarBackground,
              labelStyle: TextStyle(
                color: _settings.theme.textColor,
                fontWeight: FontWeight.bold,
              ),
              backgroundColor: _settings.theme.buttonBackground,
              side: BorderSide(
                color: _settings.theme.boxBackground,
              )
            ),

            colorScheme: ColorScheme.fromSeed(
              seedColor: _settings.theme.backgroundColor,
              primary: _settings.theme.textColor,
              primaryContainer: _settings.theme.buttonBackground,
              secondaryContainer: _settings.theme.backgroundColor,
              tertiaryContainer: _settings.theme.boxBackground,
            ),

            timePickerTheme: TimePickerThemeData(
              backgroundColor: _settings.theme.backgroundColor,
              hourMinuteColor: 
                WidgetStateColor.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.selected)) {
                    return _settings.theme.topBarBackground;
                  }else {
                    return _settings.theme.boxBackground;
                  }
                },
              ),
              hourMinuteTextColor: _settings.theme.textColor,
              dayPeriodColor:
                WidgetStateColor.resolveWith((Set<WidgetState> states) {
                  if (states.contains(WidgetState.selected)) {
                    return _settings.theme.topBarBackground;
                  }else {
                    return _settings.theme.boxBackground;
                  }
                },
              ),
              dayPeriodTextColor: _settings.theme.textColor,
              dialBackgroundColor: _settings.theme.boxBackground,
              dialHandColor: _settings.theme.topBarBackground,
              dialTextColor: MaterialStateColor.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return _settings.theme.textColor;
                }
                return _settings.theme.textColor;
              }),
            ),

            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: _settings.theme.buttonBackground,
                foregroundColor: _settings.theme.textColor,
              ),
            ),

            switchTheme: SwitchThemeData(
              thumbColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return _settings.theme.topBarBackground;
                }
                return _settings.theme.boxBackground;
              }),
              trackColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return _settings.theme.buttonBackground;
                }
                return _settings.theme.buttonBackground;
              }),
            ),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      ); //Launches bottom nav app
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'The B Team Presents...',
              style: TextStyle(
                fontSize: 24,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            LoadingAnimationWidget.staggeredDotsWave(
              color: Colors.white,
              size: 50,
            ),
          ],
        ),
      ),
    );
  }
}
