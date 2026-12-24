import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Вошедший пользователь. Остальное приложение не зависит от классов Firebase.
class AppUser extends Equatable {
  const AppUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  List<Object?> get props => [id, email];
}

/// Интерфейс нужен, чтобы в тестах подставить вход без Firebase.
abstract interface class AuthRepository {
  /// Сразу отдаёт сохранённую сессию, затем каждый вход и выход.
  Stream<AppUser?> watchUser();
  Future<void> signIn(String email, String password);
  Future<AppUser> register(String email, String password);
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  static AppUser? _toAppUser(User? user) {
    return user == null ? null : AppUser(id: user.uid, email: user.email ?? '');
  }

  @override
  Stream<AppUser?> watchUser() => _auth.authStateChanges().map(_toAppUser);

  @override
  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<AppUser> register(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _toAppUser(credential.user)!;
  }

  @override
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() => _auth.signOut();
}
