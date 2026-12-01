
enum DreamMood {
  good,
  bad,
}

enum SleepNoteImpact {
  positive,
  negative,
}

class SleepLog {
  final String id;
  final DateTime bedtime;
  final DateTime wakeUpTime;

  final int? sleepQuality;
  final int? restedRating;

  // Dream journal fields
  final String? dreamDescription;
  final DreamMood? dreamMood;

  // Sleep factors and notes
  final String? sleepNotes;
  final SleepNoteImpact? sleepNoteImpact;

  const SleepLog({
    required this.id,
    required this.bedtime,
    required this.wakeUpTime,
    this.sleepQuality,
    this.restedRating,
    this.dreamDescription,
    this.dreamMood,
    this.sleepNotes,
    this.sleepNoteImpact,
  });

  Duration get duration => wakeUpTime.difference(bedtime);

  String get formattedDuration {
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '$hours hr $minutes min';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bedtime': bedtime.toIso8601String(),
      'wakeUpTime': wakeUpTime.toIso8601String(),
      'sleepQuality': sleepQuality,
      'restedRating': restedRating,
      'dreamDescription': dreamDescription,
      'dreamMood': dreamMood?.name,
      'sleepNotes': sleepNotes,
      'sleepNoteImpact': sleepNoteImpact?.name,
    };
  }

  factory SleepLog.fromJson(Map<String, dynamic> json) {
    final moodValue = json['dreamMood'] as String?;
    final impactValue = json['sleepNoteImpact'] as String?;

    DreamMood? parsedMood;
    SleepNoteImpact? parsedImpact;

    DreamMood? parsedMood;

    for (final mood in DreamMood.values) {
      if (mood.name == moodValue) {
        parsedMood = mood;
        break;
      }
    }

    for (final impact in SleepNoteImpact.values) {
      if (impact.name == impactValue) {
        parsedImpact = impact;
        break;
      }
    }

    return SleepLog(
      id: json['id'] as String,
      bedtime: DateTime.parse(json['bedtime'] as String),
      wakeUpTime: DateTime.parse(json['wakeUpTime'] as String),
      sleepQuality: (json['sleepQuality'] as num?)?.toInt(),
      restedRating: (json['restedRating'] as num?)?.toInt(),
      dreamDescription: json['dreamDescription'] as String?,
      dreamMood: parsedMood,
      sleepNotes: json['sleepNotes'] as String?,
      sleepNoteImpact: parsedImpact,
    );
  }
}
