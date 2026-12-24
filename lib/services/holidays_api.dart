import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/holiday.dart';

part 'holidays_api.g.dart';

/// Описание запроса. Реализацию в holidays_api.g.dart пишет retrofit_generator.
@RestApi()
abstract class HolidaysApi {
  factory HolidaysApi(Dio dio, {String? baseUrl}) = _HolidaysApi;

  /// Ответ может быть пустым (204), поэтому список допускает null.
  @GET('/PublicHolidays/{year}/{country}')
  Future<List<Holiday>?> getPublicHolidays(
    @Path('year') int year,
    @Path('country') String country,
  );
}
