import 'package:equatable/equatable.dart';

import '../../models/user_profile.dart';
import '../../utils/app_failure.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.profile,
    this.isSaving = false,
    this.failure,
  });

  /// null, пока профиль загружается.
  final UserProfile? profile;
  final bool isSaving;
  final AppFailure? failure;

  @override
  List<Object?> get props => [profile, isSaving, failure];
}
