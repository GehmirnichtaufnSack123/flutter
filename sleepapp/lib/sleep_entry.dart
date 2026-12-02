const int minimumBedTargetMinutes = 360;
const int bedTargetStepMinutes = 15;
const int bedOverrunToleranceMinutes = 15;

class SleepEntry {
  const SleepEntry({
    required this.id,
    required this.date,
    required this.bedTime,
    required this.sleepTime,
    required this.wakeTime,
    required this.awakePeriods,
    required this.comment,
    required this.bedTargetAtEntry,
  });

  final int id;
  final String date;
  final String bedTime;
  final String sleepTime;
  final String wakeTime;
  final List<int> awakePeriods;
  final String comment;
  final int bedTargetAtEntry;

  SleepCalculation get calculation => calculateSleep(this);

  bool get bedTargetExceeded =>
      calculation.timeInBed > bedTargetAtEntry + bedOverrunToleranceMinutes;

  SleepEntry copyWith({String? comment}) => SleepEntry(
    id: id,
    date: date,
    bedTime: bedTime,
    sleepTime: sleepTime,
    wakeTime: wakeTime,
    awakePeriods: awakePeriods,
    comment: comment ?? this.comment,
    bedTargetAtEntry: bedTargetAtEntry,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'date': date,
    'bedTime': bedTime,
    'sleepTime': sleepTime,
    'wakeTime': wakeTime,
    'awakePeriods': awakePeriods,
    'comment': comment,
    'bedTargetAtEntry': bedTargetAtEntry,
  };

  factory SleepEntry.fromJson(Map<String, Object?> json) {
    final date = json['date'];
    final bedTime = json['bedTime'];
    final sleepTime = json['sleepTime'];
    final wakeTime = json['wakeTime'];
    if (date is! String ||
        bedTime is! String ||
        sleepTime is! String ||
        wakeTime is! String) {
      throw const FormatException('Unvollständiger Schlafeintrag.');
    }

    final rawAwakePeriods = json['awakePeriods'];
    final awakePeriods = rawAwakePeriods is List
        ? rawAwakePeriods
              .map(_awakePeriodMinutes)
              .where((minutes) => minutes > 0)
              .toList()
        : <int>[];
    final rawId = json['id'];
    final rawTarget = json['bedTargetAtEntry'];

    return SleepEntry(
      id: rawId is num
          ? rawId.toInt()
          : DateTime.parse(date).millisecondsSinceEpoch,
      date: date,
      bedTime: bedTime,
      sleepTime: sleepTime,
      wakeTime: wakeTime,
      awakePeriods: awakePeriods,
      comment: json['comment'] is String ? json['comment']! as String : '',
      bedTargetAtEntry: rawTarget is num
          ? rawTarget.toInt()
          : minimumBedTargetMinutes,
    );
  }
}

class SleepCalculation {
  const SleepCalculation({
    required this.timeInBed,
    required this.sleepDuration,
    required this.sleepLatency,
    required this.midNightAwake,
    required this.totalAwake,
    required this.efficiency,
  });

  final int timeInBed;
  final int sleepDuration;
  final int sleepLatency;
  final int midNightAwake;
  final int totalAwake;
  final int efficiency;
}

SleepCalculation calculateSleep(SleepEntry entry) {
  final bed = _timeToMinutes(entry.bedTime);
  final sleep = _timeToMinutes(entry.sleepTime);
  final wake = _timeToMinutes(entry.wakeTime);
  final timeInBed = _minutesBetween(bed, wake);
  final sleepLatency = _minutesBetween(bed, sleep);
  final midNightAwake = entry.awakePeriods.fold<int>(
    0,
    (total, minutes) => total + minutes,
  );
  final totalAwake = sleepLatency + midNightAwake;
  final sleepDuration = timeInBed > totalAwake ? timeInBed - totalAwake : 0;
  final efficiency = timeInBed > 0
      ? (sleepDuration / timeInBed * 100).round()
      : 0;

  return SleepCalculation(
    timeInBed: timeInBed,
    sleepDuration: sleepDuration,
    sleepLatency: sleepLatency,
    midNightAwake: midNightAwake,
    totalAwake: totalAwake,
    efficiency: efficiency,
  );
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (hours == 0) return '$remainingMinutes Min';
  if (remainingMinutes == 0) return '$hours Std';
  return '$hours Std $remainingMinutes Min';
}

String formatBedTarget(int minutes) {
  final hours = minutes ~/ 60;
  final remainingMinutes = minutes % 60;
  if (remainingMinutes == 0) return '$hours Std';
  return '$hours Std $remainingMinutes Min';
}

bool canIncreaseBedTarget(List<SleepEntry> entries, {String? afterDate}) {
  final eligible =
      entries
          .where(
            (entry) => afterDate == null || entry.date.compareTo(afterDate) > 0,
          )
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
  if (eligible.length < 7) return false;
  final recent = eligible.take(7).toList();
  final average =
      recent.fold<int>(
        0,
        (total, entry) => total + entry.calculation.efficiency,
      ) /
      recent.length;
  return average > 85;
}

int _timeToMinutes(String time) {
  final parts = time.split(':');
  if (parts.length != 2) {
    throw FormatException('Ungültige Uhrzeit: $time');
  }
  final hours = int.tryParse(parts[0]);
  final minutes = int.tryParse(parts[1]);
  if (hours == null ||
      minutes == null ||
      hours < 0 ||
      hours > 23 ||
      minutes < 0 ||
      minutes > 59) {
    throw FormatException('Ungültige Uhrzeit: $time');
  }
  return hours * 60 + minutes;
}

int _minutesBetween(int start, int end) {
  final difference = end - start;
  return difference < 0 ? difference + 24 * 60 : difference;
}

int _awakePeriodMinutes(Object? value) {
  if (value is num) return value.toInt();
  if (value is Map<String, dynamic>) {
    final start = value['start'];
    final end = value['end'];
    if (start is String && end is String) {
      try {
        final startMinutes = _timeToMinutes(start);
        final endMinutes = _timeToMinutes(end);
        final duration = _minutesBetween(startMinutes, endMinutes);
        return duration == 0 ? 15 : duration;
      } on FormatException {
        return 15;
      }
    }
  }
  return int.tryParse('$value') ?? 0;
}
