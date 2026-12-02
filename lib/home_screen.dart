import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'views/app_top_bar.dart';
import 'views/sleep_log_screen.dart';
import 'views/sleep_calc_screen.dart';
import 'views/checklist_screen.dart';
import 'views/sleep_schedule_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _streakCount = 0;
  bool _isChecklistCompleteToday = false;

  @override
  void initState() {
    super.initState();
    _loadStreakCount();
  }

  // Get today's date in the same format as ChecklistScreen.
  String _getTodayDate() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  // Load streak and today's checklist completion status.
  Future<void> _loadStreakCount() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _streakCount = prefs.getInt('streakCount') ?? 0;

      _isChecklistCompleteToday =
          prefs.getString('lastCompletedDate') == _getTodayDate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Home'),

      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'The Sweet Dreams App',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SleepLogScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bedtime),
                  label: const Text('Log My Sleep'),
                ),

                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ChecklistScreen(),
                      ),
                    );

                    // Refresh streak and fire icon when returning.
                    await _loadStreakCount();
                  },
                  icon: const Icon(Icons.checklist),
                  label: const Text('Daily Check List'),
                ),

                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SleepCalcScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calculate),
                  label: const Text('Calculate A Sleep Schedule'),
                ),
              ],
            ),
          ),

          // Streak Counter
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: _isChecklistCompleteToday
                    ? Colors.orange.withOpacity(0.15)
                    : Colors.grey.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isChecklistCompleteToday
                      ? Colors.orange
                      : Colors.grey,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: _isChecklistCompleteToday
                        ? Colors.deepOrange
                        : Colors.grey,
                    size: 24,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '$_streakCount',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _isChecklistCompleteToday
                          ? Colors.deepOrange
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'The Sweet Dreams App',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 24),

              // Log My Sleep Button
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SleepLogScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.bedtime),
                label: const Text('Log My Sleep'),
              ),

              const SizedBox(height: 16),

              // Featured Articles Button
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChecklistScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.checklist),
                label: const Text('Daily Check List'),
              ),

              const SizedBox(height: 16),

              // Calculate Sleep Schedule Button
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SleepCalcScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.calculate),
                label: const Text('Calculate A Sleep Schedule'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SleepScheduleScreen(),
                  ),
                ),
                icon: const Icon(Icons.calendar_month),
                label: const Text('Sleep Schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
