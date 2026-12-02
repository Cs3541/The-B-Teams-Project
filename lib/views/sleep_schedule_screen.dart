import 'package:flutter/material.dart';

import '../models/sleep_alerts_model.dart';
import '../models/sleep_log_model.dart';
import '../models/sleep_schedule_model.dart';
import '../models/weekly_sleep_summary.dart';
import '../presenters/sleep_log_presenter.dart';
import '../presenters/sleep_schedule_presenter.dart';
import 'app_top_bar.dart';

class SleepScheduleScreen extends StatefulWidget {
  const SleepScheduleScreen({super.key});

  @override
  State<SleepScheduleScreen> createState() => _SleepScheduleScreenState();
}

class _SleepScheduleScreenState extends State<SleepScheduleScreen>
    with WidgetsBindingObserver {
  final _presenter = SleepSchedulePresenter();
  final _alerts = SleepAlertsModel();
  final _goal = TextEditingController();
  final _days = <int, DailySleepSchedule>{};
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  List<SleepLog>? _logs;
  Map<String, bool> _permissions = {};
  bool _ready = false;
  bool _busy = false;
  bool _bedtime = false;
  bool _wake = false;
  bool _recap = false;
  bool _review = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  Future<void> _load() async {
    await _presenter.load();
    if (!mounted) return;
    if (!_presenter.isLoaded) {
      setState(() => _message = _presenter.error);
      return;
    }
    final settings = _presenter.settings;
    setState(() {
      _days.addEntries(settings.days.map((day) => MapEntry(day.weekday, day)));
      _goal.text = settings.weeklyGoalMinutes?.toString() ?? '';
      _bedtime = settings.bedtimeReminders;
      _wake = settings.wakeAlarms;
      _recap = settings.weeklyRecaps;
      _review = settings.weeklyGoalReviews;
      _ready = true;
      _message = null;
    });
    await _refreshPermissions();
    await _refreshLogs();
  }

  Future<void> _refreshPermissions() async {
    try {
      final permissions = await _alerts.status();
      if (mounted) setState(() => _permissions = permissions);
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not check Android alert permissions.');
      }
    }
  }

  Future<void> _refreshLogs() async {
    try {
      final logs = await SleepLogPresenter().loadLogs();
      if (mounted) setState(() => _logs = logs);
    } catch (_) {
      if (mounted) setState(() => _logs = null);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _editDay(int day) async {
    final saved = _days[day];
    final bed = await showTimePicker(
      context: context,
      helpText: 'Bedtime on ${_weekdays[day - 1]}',
      initialTime: TimeOfDay(
        hour: saved?.bedtime.hour ?? 22,
        minute: saved?.bedtime.minute ?? 0,
      ),
    );
    if (bed == null || !mounted) return;
    final wake = await showTimePicker(
      context: context,
      helpText: 'Wake time',
      initialTime: TimeOfDay(
        hour: saved?.wakeTime.hour ?? 7,
        minute: saved?.wakeTime.minute ?? 0,
      ),
    );
    if (wake == null || !mounted) return;
    if (bed == wake) {
      setState(() => _message = 'Choose different bed and wake times.');
      return;
    }
    setState(() {
      _days[day] = DailySleepSchedule(
        weekday: day,
        bedtime: SleepClockTime(bed.hour, bed.minute),
        wakeTime: SleepClockTime(wake.hour, wake.minute),
      );
      _message = null;
    });
  }

  Future<void> _save() async {
    final goalText = _goal.text.trim();
    final goal = int.tryParse(goalText);
    if ((goalText.isNotEmpty && (goal == null || goal < 1 || goal > 10080)) ||
        (_review && goal == null)) {
      setState(
        () => _message = 'Enter a weekly goal of 1 to 10,080 minutes, or leave it blank with goal alerts off.',
      );
      return;
    }
    if ((_bedtime || _wake) && _days.isEmpty) {
      setState(
        () => _message =
            'Set at least one weekday before enabling bed or wake alerts.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (_alerts.supported && (_bedtime || _wake || _recap || _review)) {
        final permissions = await _alerts.status();
        if (!mounted) return;
        if (permissions['notifications'] != true ||
            (_wake && permissions['exact'] != true)) {
          setState(() {
            _permissions = permissions;
            _message = permissions['notifications'] != true
                ? 'Allow notifications before saving enabled alerts.'
                : 'Allow exact wake alarms before saving wake alarms.';
          });
          return;
        }
      }
      final settings = SleepSchedulePreferences(
        days: _days.values,
        weeklyGoalMinutes: goal,
        bedtimeReminders: _bedtime,
        wakeAlarms: _wake,
        weeklyRecaps: _recap,
        weeklyGoalReviews: _review,
        recapWeekday: _presenter.settings.recapWeekday,
        recapTime: _presenter.settings.recapTime,
      );
      if (!await _presenter.save(settings)) {
        if (mounted) setState(() => _message = _presenter.error);
        return;
      }
      await _alerts.schedule(_presenter.nextNotificationPlans(), goal);
      if (mounted) setState(() => _message = 'Sleep schedule saved.');
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = 'Schedule saved, but Android alerts could not be set. Try saving again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _time(SleepClockTime time) =>
      TimeOfDay(hour: time.hour, minute: time.minute).format(context);

  Widget _summary() {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly sleep', style: Theme.of(context).textTheme.titleLarge),
          if (_logs == null)
          TextButton(
            onPressed: _refreshLogs,
            child: const Text('Load sleep logs'),
          )
        else
          for (final offset in [0, -7])
            _weekRow(
              offset == 0 ? 'This week' : 'Last week',
              _presenter.weeklySummary(
                logs: _logs!,
                weekStart: DateTime(
                  monday.year,
                  monday.month,
                  monday.day + offset,
                ),
                now: now,
              ),
            ),
        ],
      ),
    );
  }

  Widget _weekRow(String label, WeeklySleepSummary summary) {
    final state = switch (summary.goalStatus) {
      WeeklySleepGoalStatus.notSet => 'No goal set',
      WeeklySleepGoalStatus.inProgress => 'In progress',
      WeeklySleepGoalStatus.met => 'Goal met',
      WeeklySleepGoalStatus.missed => 'Goal missed',
    };
    final minutes = summary.totalSleep.inMinutes;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('$label · ${minutes ~/ 60}h ${minutes % 60}m logged'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            summary.goalMinutes == null
                ? state
                : '$state · ${(summary.goalProgress! * 100).round()}% of ${summary.goalMinutes} min',
          ),
          if (summary.goalProgress != null)
            LinearProgressIndicator(value: summary.goalProgress),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Sleep Schedule'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!_ready && _message == null)
            const Center(child: CircularProgressIndicator()),
          if (!_ready && _message != null)
            TextButton(
              onPressed: _load,
              child: const Text('Retry loading schedule'),
            ),
          if (_ready) ...[
            Text(
              'Weekly calendar',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (var day = 1; day <= 7; day++)
              ListTile(
                tileColor: _days.containsKey(day)
                    ? Theme.of(context).colorScheme.tertiaryContainer
                    : Theme.of(context).colorScheme.tertiaryContainer,
                title: Text(_weekdays[day - 1]),
                subtitle: Text(switch (_days[day]) {
                  final entry? =>
                    '${_time(entry.bedtime)} – ${_time(entry.wakeTime)}${entry.wakesNextDay ? ' next day' : ''}',
                  null => 'Set bed and wake times',
                }),
                onTap: _busy ? null : () => _editDay(day),
                trailing: _days.containsKey(day)
                    ? IconButton(
                        tooltip: 'Clear ${_weekdays[day - 1]}',
                        onPressed: _busy
                            ? null
                            : () => setState(() => _days.remove(day)),
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
            TextField(
              controller: _goal,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weekly sleep goal (minutes)',
                filled: true,
                fillColor: Theme.of(context).colorScheme.tertiaryContainer,
              ),
            ),
            if (_alerts.supported) ...[
              if (_permissions['notifications'] != true)
                TextButton(
                  onPressed: _alerts.requestNotifications,
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: const Text('Allow notifications'),
                ),
              if (_permissions['exact'] != true)
                TextButton(
                  onPressed: _alerts.requestExactAlarms,
                  style: TextButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: const Text('Allow exact wake alarms'),
                ),
            ] else
              const Text('Scheduled alerts are available on Android.'),
            SwitchListTile(
              tileColor: Theme.of(context).colorScheme.tertiaryContainer,
              title: const Text('Bedtime reminders'),
              value: _bedtime,
              onChanged: _busy || !_alerts.supported
                  ? null
                  : (value) => setState(() => _bedtime = value),
            ),
            SwitchListTile(
              tileColor: Theme.of(context).colorScheme.tertiaryContainer,
              title: const Text('Wake alarms'),
              value: _wake,
              onChanged: _busy || !_alerts.supported
                  ? null
                  : (value) => setState(() => _wake = value),
            ),
            SwitchListTile(
              tileColor: Theme.of(context).colorScheme.tertiaryContainer,
              title: const Text('Weekly recap'),
              subtitle: Text(
                '${_weekdays[_presenter.settings.recapWeekday - 1]} at ${_time(_presenter.settings.recapTime)}',
              ),
              value: _recap,
              onChanged: _busy || !_alerts.supported
                  ? null
                  : (value) => setState(() => _recap = value),
            ),
            SwitchListTile(
              tileColor: Theme.of(context).colorScheme.tertiaryContainer,
              title: const Text('Missed weekly goal alerts'),
              value: _review,
              onChanged: _busy || !_alerts.supported
                  ? null
                  : (value) => setState(() => _review = value),
            ),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: const Text('Save schedule'),
            ),
            const SizedBox(height: 16),
            _summary(),
          ],
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _goal.dispose();
    _presenter.dispose();
    super.dispose();
  }
}
