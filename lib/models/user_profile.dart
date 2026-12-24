import 'package:equatable/equatable.dart';

/// Данные студента из документа users/{uid}.
class UserProfile extends Equatable {
  const UserProfile({this.name = '', this.group = ''});

  final String name;
  final String group;

  factory UserProfile.fromFirestore(Map<String, dynamic> data) {
    return UserProfile(
      name: data['name'] as String? ?? '',
      group: data['group'] as String? ?? '',
    );
  }

  /// Первые буквы имени и фамилии для аватара.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    return words.take(2).map((word) => word[0].toUpperCase()).join();
  }

  @override
  List<Object?> get props => [name, group];
}
