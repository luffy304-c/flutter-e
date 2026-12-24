// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'holiday.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Holiday _$HolidayFromJson(Map<String, dynamic> json) => Holiday(
  date: DateTime.parse(json['date'] as String),
  localName: json['localName'] as String,
  name: json['name'] as String,
);

Map<String, dynamic> _$HolidayToJson(Holiday instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'localName': instance.localName,
  'name': instance.name,
};
