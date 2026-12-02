import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_top_bar.dart';
import 'dart:async';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen>
    with WidgetsBindingObserver {

  bool _firstChecked = false;
  bool _secondChecked = false;
  bool _thirdChecked = false;

  bool _isLoading = true;

  Timer? _midnightTimer;

  // Get today's date in YYYY-MM-DD format.
  String _getTodayDate() {
    final now = DateTime.now();

    return '${now.year}-${now.month}-${now.day}';
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _loadChecklist();
    _scheduleMidnightReset();
  }

  // Load the checklist from SharedPreferences.
  Future<void> _loadChecklist() async {
    final prefs = await SharedPreferences.getInstance();

    final savedDate = prefs.getString('checklistDate');
    final today = _getTodayDate();

    // Reset checklist if it is a new day.
    if (savedDate != today) {
      await _resetChecklist(prefs);
      return;
    }

    if (!mounted) return;

    setState(() {
      _firstChecked = prefs.getBool('logSleep') ?? false;
      _secondChecked = prefs.getBool('writeJournal') ?? false;
      _thirdChecked = prefs.getBool('writeSleepData') ?? false;

      _isLoading = false;
    });
  }

  // Update and save checkbox values.
  Future<void> _updateCheckbox(String key, bool value) async {
    if (!mounted) return;

    setState(() {
      if (key == 'logSleep') {
        _firstChecked = value;
      } else if (key == 'writeJournal') {
        _secondChecked = value;
      } else if (key == 'writeSleepData') {
        _thirdChecked = value;
      }
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('checklistDate', _getTodayDate());

    await prefs.setBool('logSleep', _firstChecked);
    await prefs.setBool('writeJournal', _secondChecked);
    await prefs.setBool('writeSleepData', _thirdChecked);

    // Check whether all three tasks are completed.
    if (_firstChecked && _secondChecked && _thirdChecked) {
      await _completeDailyChecklist(prefs);
    }
  }

  // Increase streak only once per day.
  Future<void> _completeDailyChecklist(
    SharedPreferences prefs,
  ) async {
    final today = _getTodayDate();

    final lastCompleted = prefs.getString('lastCompletedDate');

    // Prevent multiple streak increases on the same day.
    if (lastCompleted == today) {
      return;
    }

    int currentStreak = prefs.getInt('streakCount') ?? 0;

    currentStreak++;

    await prefs.setInt('streakCount', currentStreak);
    await prefs.setString('lastCompletedDate', today);

    debugPrint('NEW STREAK: $currentStreak');
  }

  // Reset all checklist items.
  Future<void> _resetChecklist(SharedPreferences prefs) async {
    await prefs.setBool('logSleep', false);
    await prefs.setBool('writeJournal', false);
    await prefs.setBool('writeSleepData', false);

    await prefs.setString('checklistDate', _getTodayDate());

    if (!mounted) return;

    setState(() {
      _firstChecked = false;
      _secondChecked = false;
      _thirdChecked = false;

      _isLoading = false;
    });
  }

  // Schedule checklist reset for midnight.
  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();

    final now = DateTime.now();

    final midnight = DateTime(
      now.year,
      now.month,
      now.day + 1,
    );

    _midnightTimer = Timer(
      midnight.difference(now),
      () async {
        final prefs = await SharedPreferences.getInstance();

        await _resetChecklist(prefs);

        if (mounted) {
          _scheduleMidnightReset();
        }
      },
    );
  }

  // Refresh checklist when app returns to the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadChecklist();
      _scheduleMidnightReset();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();

    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Daily Check List'),

      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Log Sleep
                  CheckboxListTile(
                    title: const Text('Log Sleep'),
                    value: _firstChecked,
                    onChanged: (value) {
                      _updateCheckbox('logSleep', value ?? false);
                    },
                  ),

                  // Write Journal
                  CheckboxListTile(
                    title: const Text('Write Journal'),
                    value: _secondChecked,
                    onChanged: (value) {
                      _updateCheckbox('writeJournal', value ?? false);
                    },
                  ),

                  // Write Sleep Data
                  CheckboxListTile(
                    title: const Text('Write Sleep Data'),
                    value: _thirdChecked,
                    onChanged: (value) {
                      _updateCheckbox('writeSleepData', value ?? false);
                    },
                  ),
                ],
              ),
            ),
    );
  }
}