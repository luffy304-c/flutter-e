import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import 'offline_write.dart';

abstract interface class ProfileRepository {
  Stream<UserProfile> watchProfile(String userId);
  Future<void> saveProfile(String userId, UserProfile profile);
  Future<void> addDeviceToken(String userId, String token);
  Future<void> removeDeviceToken(String userId, String token);
}

/// Профиль и токены устройств лежат в документе users/{uid}.
class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _document(String userId) =>
      _firestore.collection('users').doc(userId);

  @override
  Stream<UserProfile> watchProfile(String userId) {
    return _document(userId).snapshots().map(
      (snapshot) => UserProfile.fromFirestore(snapshot.data() ?? const {}),
    );
  }

  @override
  Future<void> saveProfile(String userId, UserProfile profile) {
    // merge: обновляем только имя и группу, токены устройств не трогаем.
    return _document(userId).set({
      'name': profile.name,
      'group': profile.group,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).orQueuedOffline();
  }

  @override
  Future<void> addDeviceToken(String userId, String token) {
    return _document(userId).set({
      'fcmTokens': FieldValue.arrayUnion([token]),
    }, SetOptions(merge: true)).orQueuedOffline();
  }

  @override
  Future<void> removeDeviceToken(String userId, String token) {
    return _document(userId).set({
      'fcmTokens': FieldValue.arrayRemove([token]),
    }, SetOptions(merge: true)).orQueuedOffline();
  }
}
