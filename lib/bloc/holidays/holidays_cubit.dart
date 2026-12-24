import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/holidays_repository.dart';
import '../../utils/app_failure.dart';
import 'holidays_state.dart';

class HolidaysCubit extends Cubit<HolidaysState> {
  HolidaysCubit(this._repository, {required int year})
    : super(HolidaysState(year: year)) {
    load(year);
  }

  final HolidaysRepository _repository;

  /// Когда пользователь листает календарь, повторно тот же год не грузим.
  Future<void> showYear(int year) async {
    if (year != state.year) await load(year);
  }

  Future<void> load(int year) async {
    emit(HolidaysState(year: year));
    HolidaysState next;
    try {
      final (:holidays, :isFromCache) = await _repository.getHolidays(year);
      next = HolidaysState(
        year: year,
        status: holidays.isEmpty
            ? HolidaysStatus.empty
            : HolidaysStatus.success,
        holidays: holidays,
        isFromCache: isFromCache,
      );
    } catch (error) {
      next = HolidaysState(
        year: year,
        status: HolidaysStatus.failure,
        failure: AppFailure.from(error),
      );
    }
    // Пока шёл запрос, пользователь мог перейти на другой год.
    if (!isClosed && state.year == year) emit(next);
  }

  Future<void> retry() => load(state.year);
}
