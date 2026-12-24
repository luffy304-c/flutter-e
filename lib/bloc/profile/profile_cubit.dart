import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/user_profile.dart';
import '../../repositories/profile_repository.dart';
import '../../utils/app_failure.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository, {required String userId})
    : _userId = userId,
      super(const ProfileState()) {
    load();
  }

  final ProfileRepository _repository;
  final String _userId;
  StreamSubscription<UserProfile>? _subscription;

  void load() {
    _subscription?.cancel();
    _subscription = _repository
        .watchProfile(_userId)
        .listen(
          (profile) =>
              emit(ProfileState(profile: profile, isSaving: state.isSaving)),
          onError: (Object error) => emit(
            ProfileState(
              profile: state.profile,
              failure: AppFailure.from(error),
            ),
          ),
        );
  }

  /// Возвращает true, если профиль сохранён.
  Future<bool> save(UserProfile profile) async {
    emit(ProfileState(profile: state.profile, isSaving: true));
    try {
      await _repository.saveProfile(_userId, profile);
      if (!isClosed) emit(ProfileState(profile: profile));
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(
          ProfileState(
            profile: state.profile,
            failure: AppFailure.from(error),
          ),
        );
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
