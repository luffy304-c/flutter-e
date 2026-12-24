import 'package:equatable/equatable.dart';

import '../../models/holiday.dart';
import '../../utils/app_failure.dart';
import '../../utils/deadline.dart';

/// Четыре состояния запроса к API: загрузка, данные, пустой ответ, ошибка.
enum HolidaysStatus { loading, success, empty, failure }

class HolidaysState extends Equatable {
  const HolidaysState({
    required this.year,
    this.status = HolidaysStatus.loading,
    this.holidays = const [],
    this.isFromCache = false,
    this.failure,
  });

  final int year;
  final HolidaysStatus status;
  final List<Holiday> holidays;

  /// Сети нет, показана сохранённая копия.
  final bool isFromCache;
  final AppFailure? failure;

  Holiday? holidayOn(DateTime day) {
    for (final holiday in holidays) {
      if (isSameDay(holiday.date, day)) return holiday;
    }
    return null;
  }

  @override
  List<Object?> get props => [year, status, holidays, isFromCache, failure];
}
