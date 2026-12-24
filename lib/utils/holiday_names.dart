import '../models/holiday.dart';

/// API отдаёт названия на казахском (localName) и английском (name).
/// Для русского переводим по дате: у этих праздников она не меняется.
const _russianNames = {
  '01-01': 'Новый год',
  '01-02': 'Новый год',
  '01-07': 'Православное Рождество',
  '03-08': 'Международный женский день',
  '03-21': 'Наурыз мейрамы',
  '03-22': 'Наурыз мейрамы',
  '03-23': 'Наурыз мейрамы',
  '05-01': 'Праздник единства народа Казахстана',
  '05-07': 'День защитника Отечества',
  '05-09': 'День Победы',
  '07-06': 'День столицы',
  '08-30': 'День Конституции',
  '10-25': 'День Республики',
  '12-16': 'День Независимости',
};

String holidayName(Holiday holiday, String languageCode) {
  final month = '${holiday.date.month}'.padLeft(2, '0');
  final day = '${holiday.date.day}'.padLeft(2, '0');
  final key = '$month-$day';

  switch (languageCode) {
    case 'kk':
      // В API это название обрывается на середине.
      return key == '05-01'
          ? 'Қазақстан халқының бірлігі мерекесі'
          : holiday.localName;
    case 'ru':
      return _russianNames[key] ?? holiday.localName;
    default:
      return holiday.name;
  }
}
