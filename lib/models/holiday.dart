import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'holiday.g.dart';

/// DTO праздника из ответа Nager.Date API.
@JsonSerializable()
class Holiday extends Equatable {
  const Holiday({
    required this.date,
    required this.localName,
    required this.name,
  });

  final DateTime date;

  /// Название на языке страны.
  final String localName;

  /// Название на английском.
  final String name;

  factory Holiday.fromJson(Map<String, dynamic> json) =>
      _$HolidayFromJson(json);

  Map<String, dynamic> toJson() => _$HolidayToJson(this);

  @override
  List<Object?> get props => [date, localName, name];
}
