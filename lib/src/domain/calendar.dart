import 'package:equatable/equatable.dart';

/// Dia do calendário, sem hora nem fuso.
class LocalDate extends Equatable implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.fromEpochDays(int epochDays) {
    final date = DateTime.fromMillisecondsSinceEpoch(
      epochDays * Duration.millisecondsPerDay,
      isUtc: true,
    );
    return LocalDate(date.year, date.month, date.day);
  }

  final int year;
  final int month;
  final int day;

  int get epochDays =>
      DateTime.utc(year, month, day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Quantos dias do calendário faltam daqui até [other] (negativo se [other] é antes).
  int daysUntil(LocalDate other) => other.epochDays - epochDays;

  LocalDate minusDays(int days) => LocalDate.fromEpochDays(epochDays - days);

  @override
  int compareTo(LocalDate other) => epochDays.compareTo(other.epochDays);

  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  List<Object?> get props => [year, month, day];

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// O fuso em que contamos os dias: o do celular, no app; UTC, nos testes.
abstract interface class DayZone {
  /// O dia do calendário em que cai [instant].
  LocalDate dateOf(DateTime instant);

  /// O instante em que o dia [date] começa.
  DateTime startOfDay(LocalDate date);
}

/// Fuso do celular, lido a cada uso.
class SystemDayZone implements DayZone {
  const SystemDayZone();

  @override
  LocalDate dateOf(DateTime instant) {
    final local = instant.toLocal();
    return LocalDate(local.year, local.month, local.day);
  }

  @override
  DateTime startOfDay(LocalDate date) =>
      DateTime(date.year, date.month, date.day).toUtc();
}

/// Dias em UTC, para os testes não dependerem do fuso da máquina.
class UtcDayZone implements DayZone {
  const UtcDayZone();

  @override
  LocalDate dateOf(DateTime instant) {
    final utc = instant.toUtc();
    return LocalDate(utc.year, utc.month, utc.day);
  }

  @override
  DateTime startOfDay(LocalDate date) =>
      DateTime.utc(date.year, date.month, date.day);
}
