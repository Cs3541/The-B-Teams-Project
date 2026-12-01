import 'package:flutter/material.dart';

import 'app_top_bar.dart';
import '../models/sleep_log_model.dart';
import '../presenters/sleep_log_presenter.dart';

class SleepLogScreen extends StatefulWidget {
  const SleepLogScreen({super.key});

  @override
  State<SleepLogScreen> createState() => _SleepLogScreenState();
}

class _SleepLogScreenState extends State<SleepLogScreen> {
  final SleepLogPresenter _presenter = SleepLogPresenter();

  final TextEditingController _notesController =
      TextEditingController();
  final TextEditingController _dreamController =
      TextEditingController();

  final PageController _weekController = PageController();

  TimeOfDay? _bedtime;
  TimeOfDay? _wakeUpTime;
  int? _sleepQuality;
  int? _restedRating;

  DreamMood? _dreamMood;
  SleepNoteImpact? _sleepNoteImpact;

  List<SleepLog> _logs = [];

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  @override
  void dispose() {
    _notesController.dispose();
    _dreamController.dispose();
    _weekController.dispose();
    super.dispose();
  }

  Future<void> _loadLogs() async {
    try {
      final logs = await _presenter.loadLogs();

      if (!mounted) return;

      setState(() {
        _logs = logs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() => _loading = false);
      _showMessage(error.toString());
    }
  }

  DateTime _combineDateAndTime(
    DateTime date,
    TimeOfDay time,
  ) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  DateTime _formatBedtime(TimeOfDay time) {
    final now = DateTime.now();
    var result = _combineDateAndTime(now, time);

    if (result.isAfter(now)) {
      result = result.subtract(const Duration(days: 1));
    }

    return result;
  }

  DateTime _formatWakeUp(
    TimeOfDay time,
    DateTime bedtime,
  ) {
    var result = _combineDateAndTime(bedtime, time);

    if (!result.isAfter(bedtime)) {
      result = result.add(const Duration(days: 1));
    }

    return result;
  }

  Future<void> _pickTime({
    required bool isBedtime,
  }) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: isBedtime
          ? (_bedtime ?? const TimeOfDay(hour: 23, minute: 0))
          : (_wakeUpTime ?? const TimeOfDay(hour: 7, minute: 0)),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isBedtime) {
        _bedtime = selected;
      } else {
        _wakeUpTime = selected;
      }
    });
  }

  Duration? get _previewDuration {
    if (_bedtime == null || _wakeUpTime == null) {
      return null;
    }

    final bedtime = _formatBedtime(_bedtime!);
    final wakeUp = _formatWakeUp(_wakeUpTime!, bedtime);
    final duration = wakeUp.difference(bedtime);

    if (duration <= Duration.zero ||
        duration > const Duration(hours: 24)) {
      return null;
    }

    return duration;
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    return '$hours hr $minutes min';
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return 'Select time';
    return time.format(context);
  }

  String _formatDateTime(DateTime dateTime) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(dateTime);

    final time =
        TimeOfDay.fromDateTime(dateTime).format(context);

    return '$date at $time';
  }

  // Get the Monday of the week containing this date.
  DateTime _weekStart(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);

    return day.subtract(
      Duration(days: day.weekday - DateTime.monday),
    );
  }

  // Group sleep logs into weeks, newest week first.
  List<MapEntry<DateTime, List<SleepLog>>> get _weeklyGroups {
    final groups = <DateTime, List<SleepLog>>{};

    for (final log in _logs) {
      final week = _weekStart(log.bedtime);

      groups.putIfAbsent(week, () => []);
      groups[week]!.add(log);
    }

    final entries = groups.entries.toList();

    for (final entry in entries) {
      entry.value.sort(
        (a, b) => b.bedtime.compareTo(a.bedtime),
      );
    }

    entries.sort(
      (a, b) => b.key.compareTo(a.key),
    );

    return entries;
  }

  String _formatWeek(DateTime start) {
    final end = start.add(const Duration(days: 6));

    final formatter =
        MaterialLocalizations.of(context);

    return '${formatter.formatMediumDate(start)} – '
        '${formatter.formatMediumDate(end)}';
  }

  Widget _buildRatingSelector({
    required String title,
    required String description,
    required int? selectedRating,
    required ValueChanged<int> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          description,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: List.generate(5, (index) {
            final rating = index + 1;

            return ChoiceChip(
              label: Text('$rating'),
              selected: selectedRating == rating,
              onSelected: (_) => onSelected(rating),
            );
          }),
        ),
      ],
    );
  }

  // DREAM JOURNAL SECTION
  Widget _buildDreamNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dream Journal',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'What did you dream about?',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dreamController,
          maxLines: 4,
          maxLength: 1000,
          decoration: const InputDecoration(
            hintText: 'Write down anything you remember about your dream...',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How did the dream feel?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: [
            ChoiceChip(
              avatar: const Icon(
                Icons.sentiment_satisfied_outlined,
                size: 18,
              ),
              label: const Text('Good'),
              selected: _dreamMood == DreamMood.good,
              onSelected: (_) {
                setState(() => _dreamMood = DreamMood.good);
              },
            ),
            ChoiceChip(
              avatar: const Icon(
                Icons.sentiment_dissatisfied_outlined,
                size: 18,
              ),
              label: const Text('Bad'),
              selected: _dreamMood == DreamMood.bad,
              onSelected: (_) {
                setState(() => _dreamMood = DreamMood.bad);
              },
            ),
          ],
        ),
        if (_dreamMood != null)
          TextButton(
            onPressed: () => setState(() => _dreamMood = null),
            child: const Text('Clear dream mood'),
          ),
      ],
    );
  }

  // SLEEP FACTORS SECTION
  Widget _buildSleepNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sleep Factors & Notes',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'What might have affected your sleep?',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 4,
          maxLength: 500,
          decoration: const InputDecoration(
            hintText:
                'Examples: Exercised today, drank coffee late, '
                'felt stressed, had a relaxing evening...',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'How did these factors affect your sleep?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children: [
            ChoiceChip(
              avatar: const Icon(
                Icons.thumb_up_outlined,
                size: 18,
              ),
              label: const Text('Positive'),
              selected:
                  _sleepNoteImpact == SleepNoteImpact.positive,
              onSelected: (_) {
                setState(() {
                  _sleepNoteImpact = SleepNoteImpact.positive;
                });
              },
            ),
            ChoiceChip(
              avatar: const Icon(
                Icons.thumb_down_outlined,
                size: 18,
              ),
              label: const Text('Negative'),
              selected:
                  _sleepNoteImpact == SleepNoteImpact.negative,
              onSelected: (_) {
                setState(() {
                  _sleepNoteImpact = SleepNoteImpact.negative;
                });
              },
            ),
          ],
        ),
        if (_sleepNoteImpact != null)
          TextButton(
            onPressed: () {
              setState(() => _sleepNoteImpact = null);
            },
            child: const Text('Clear impact selection'),
          ),
      ],
    );
  }

  Future<void> _saveLog() async {
    if (_bedtime == null || _wakeUpTime == null) {
      _showMessage(
        'Please select both bedtime and wake-up time.',
      );
      return;
    }

    if (_sleepQuality == null || _restedRating == null) {
      _showMessage(
        'Please rate your sleep quality and how rested you feel.',
      );
      return;
    }

    final dream = _dreamController.text.trim();
    final notes = _notesController.text.trim();

    if (dream.isNotEmpty && _dreamMood == null) {
      _showMessage(
        'Please choose whether your dream was good or bad.',
      );
      return;
    }

    if (notes.isNotEmpty && _sleepNoteImpact == null) {
      _showMessage(
        'Please select whether your sleep factors were positive or negative.',
      );
      return;
    }

    if (_sleepQuality == null || _restedRating == null) {
      _showMessage(
        'Please rate your sleep quality and how rested you feel.',
      );
      return;
    }

    final bedtime = _formatBedtime(_bedtime!);
    final wakeUp = _formatWakeUp(_wakeUpTime!, bedtime);
    final duration = wakeUp.difference(bedtime);

    if (duration <= Duration.zero ||
        duration > const Duration(hours: 24)) {
      _showMessage(
        'Please choose a valid sleep period of 24 hours or less.',
      );
      return;
    }

    setState(() => _saving = true);

    final log = SleepLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      bedtime: bedtime,
      wakeUpTime: wakeUp,
      sleepQuality: _sleepQuality,
      restedRating: _restedRating,
      dreamDescription: dream.isEmpty ? null : dream,
      dreamMood: dream.isEmpty ? null : _dreamMood,
      sleepNotes: notes.isEmpty ? null : notes,
      sleepNoteImpact: notes.isEmpty ? null : _sleepNoteImpact,
    );

    try {
      await _presenter.saveLog(log);

      if (!mounted) return;

      final updatedLogs = await _presenter.loadLogs();

      if (!mounted) return;

      setState(() {
        _logs = updatedLogs;

        _bedtime = null;
        _wakeUpTime = null;

        _sleepQuality = null;
        _restedRating = null;

        _dreamController.clear();
        _dreamMood = null;
        _notesController.clear();
        _sleepNoteImpact = null;

        _sleepQuality = null;
        _restedRating = null;
        _saving = false;
      });

      _showMessage('Sleep log saved successfully!');
    } catch (error) {
      if (!mounted) return;

      setState(() => _saving = false);
      _showMessage(error.toString());
    }
  }

  Future<void> _deleteLog(SleepLog log) async {
    try {
      await _presenter.deleteLog(log.id);

      if (!mounted) return;

      setState(() {
        _logs.removeWhere(
          (item) => item.id == log.id,
        );
      });

      _showMessage('Sleep log deleted.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildSleepHistoryCard(SleepLog log) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.bedtime),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MaterialLocalizations.of(context)
                            .formatFullDate(log.bedtime),
                        style: Theme.of(context)
                            .textTheme.titleMedium,
                      ),
                      Text(
                        log.formattedDuration,
                        style: Theme.of(context)
                            .textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete sleep log',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _deleteLog(log),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Bedtime: ${_formatDateTime(log.bedtime)}'),
            Text('Wake-up: ${_formatDateTime(log.wakeUpTime)}'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Sleep quality: ${log.sleepQuality ?? 'Not rated'}/5',
                  ),
                ),
                Expanded(
                  child: Text(
                    'Rested: ${log.restedRating ?? 'Not rated'}/5',
                  ),
                ),
              ],
            ),

            // Display dream journal entry in history.
            if (log.dreamDescription != null &&
                log.dreamDescription!.isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.nightlight_round, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Dream Journal',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(log.dreamDescription!),
              if (log.dreamMood != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: Icon(
                      log.dreamMood == DreamMood.good
                          ? Icons.sentiment_satisfied_outlined
                          : Icons.sentiment_dissatisfied_outlined,
                      size: 16,
                    ),
                    label: Text(
                      log.dreamMood == DreamMood.good
                          ? 'Good dream'
                          : 'Bad dream',
                    ),
                  ),
                ),
              ],
            ],

            // Display sleep factors in history.
            if (log.sleepNotes != null &&
                log.sleepNotes!.isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.notes,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sleep Factors & Notes',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(log.sleepNotes!),
              if (log.sleepNoteImpact != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Chip(
                    avatar: Icon(
                      log.sleepNoteImpact ==
                              SleepNoteImpact.positive
                          ? Icons.thumb_up_outlined
                          : Icons.thumb_down_outlined,
                      size: 16,
                    ),
                    label: Text(
                      log.sleepNoteImpact ==
                              SleepNoteImpact.positive
                          ? 'Positive impact'
                          : 'Negative impact',
                    ),
                    backgroundColor:
                        log.sleepNoteImpact ==
                                SleepNoteImpact.positive
                            ? colorScheme.primaryContainer
                            : colorScheme.errorContainer,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyHistory(
    List<MapEntry<DateTime, List<SleepLog>>> weeks,
  ) {
    if (weeks.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(
              'No sleep logs yet. Add your first one!',
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.swipe, size: 18),
            const SizedBox(width: 8),
            Text(
              'Swipe to browse your weeks',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 470,
          child: PageView.builder(
            controller: _weekController,
            itemCount: weeks.length,
            itemBuilder: (context, index) {
              final week = weeks[index];

              final totalMinutes = week.value.fold<int>(
                0,
                (total, log) =>
                    total + log.duration.inMinutes,
              );

              final averageHours =
                  week.value.isEmpty
                      ? 0.0
                      : totalMinutes /
                          week.value.length /
                          60;

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 4,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatWeek(week.key),
                        style: Theme.of(context)
                            .textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${week.value.length} sleep entries',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Average sleep: ${averageHours.toStringAsFixed(1)} hours',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const Divider(height: 20),
                      Expanded(
                        child: ListView.builder(
                          itemCount: week.value.length,
                          itemBuilder: (context, logIndex) {
                            return _buildSleepHistoryCard(
                              week.value[logIndex],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          'Week ${index + 1} of ${weeks.length}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _previewDuration;
    final weeks = _weeklyGroups;

    return Scaffold(
      appBar: const AppTopBar(title: 'Sleep Log'),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Record Your Sleep',
                          style: Theme.of(context)
                              .textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Choose when you went to bed and when you woke up.',
                        ),
                        const SizedBox(height: 20),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.bedtime),
                          title: const Text('Bedtime'),
                          subtitle: Text(
                            _formatTime(_bedtime),
                          ),
                          trailing:
                              const Icon(Icons.access_time),
                          onTap: () =>
                              _pickTime(isBedtime: true),
                        ),

                        const Divider(),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.wb_sunny_outlined,
                          ),
                          title: const Text('Wake-up time'),
                          subtitle: Text(
                            _formatTime(_wakeUpTime),
                          ),
                          trailing:
                              const Icon(Icons.access_time),
                          onTap: () =>
                              _pickTime(isBedtime: false),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .secondaryContainer,
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total sleep duration',
                              ),
                              const SizedBox(height: 6),
                              Text(
                                preview == null
                                    ? '--'
                                    : _formatDuration(preview),
                                style: Theme.of(context)
                                    .textTheme.headlineSmall,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        _buildRatingSelector(
                          title: 'Sleep quality',
                          description:
                              '1 = Very poor    5 = Excellent',
                          selectedRating: _sleepQuality,
                          onSelected: (rating) {
                            setState(() {
                              _sleepQuality = rating;
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        const SizedBox(height: 20),
                        _buildRatingSelector(
                          title: 'Sleep quality',
                          description: '1 = Very poor    5 = Excellent',
                          selectedRating: _sleepQuality,
                          onSelected: (rating) {
                            setState(() => _sleepQuality = rating);
                          },
                        ),
                        const SizedBox(height: 20),
                        _buildRatingSelector(
                          title: 'How rested did you feel?',
                          description:
                              '1 = Not rested    5 = Very well rested',
                          selectedRating: _restedRating,
                          onSelected: (rating) {
                            setState(() {
                              _restedRating = rating;
                            });
                          },
                        ),

                        const SizedBox(height: 24),

                        const Divider(),

                        const SizedBox(height: 16),

                        _buildDreamNotesSection(),

                        const SizedBox(height: 24),

                        const Divider(),

                        const SizedBox(height: 16),

                        _buildSleepNotesSection(),

                        const SizedBox(height: 20),

                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed:
                                _saving ? null : _saveLog,
                            icon: const Icon(Icons.save),
                            label: Text(
                              _saving
                                  ? 'Saving...'
                                  : 'Save Sleep Log',
                                  
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  'Weekly Sleep History',
                  style: Theme.of(context)
                      .textTheme.titleLarge,
                ),

                const SizedBox(height: 12),

                _buildWeeklyHistory(weeks),
                const SizedBox(height: 8),
                if (_logs.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No sleep logs yet. Add your first one!',
                        ),
                      ),
                    ),
                  )
                else
                  ..._logs.map(
                    (log) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.bedtime),
                        ),
                        title: Text(log.formattedDuration),
                        subtitle: Text(
                          'Bed: ${_formatDateTime(log.bedtime)}\n'
                          'Wake: ${_formatDateTime(log.wakeUpTime)}\n'
                          'Sleep quality: '
                          '${log.sleepQuality ?? 'Not rated'}/5\n'
                          'How rested: '
                          '${log.restedRating ?? 'Not rated'}/5',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          tooltip: 'Delete sleep log',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteLog(log),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}