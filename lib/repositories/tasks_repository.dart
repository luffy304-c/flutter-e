import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/study_task.dart';
import 'offline_write.dart';

abstract interface class TasksRepository {
  Stream<List<StudyTask>> watchTasks(String userId);
  Future<void> saveTask(String userId, StudyTask task);
  Future<void> setDone(String userId, String taskId, bool isDone);
  Future<void> deleteTask(String userId, String taskId);
}

/// Задачи лежат в users/{uid}/tasks/{taskId}: у каждого студента свои.
class FirestoreTasksRepository implements TasksRepository {
  FirestoreTasksRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasks(String userId) =>
      _firestore.collection('users').doc(userId).collection('tasks');

  @override
  Stream<List<StudyTask>> watchTasks(String userId) {
    return _tasks(userId).orderBy('deadline').snapshots().map((snapshot) {
      return [
        for (final document in snapshot.docs)
          StudyTask.fromFirestore(document.id, document.data()),
      ];
    });
  }

  /// Создаёт задачу, если id пустой, иначе обновляет существующую.
  @override
  Future<void> saveTask(String userId, StudyTask task) {
    final isNew = task.id.isEmpty;
    final document = isNew ? _tasks(userId).doc() : _tasks(userId).doc(task.id);

    return document.set({
      ...task.toFirestore(),
      if (isNew) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true)).orQueuedOffline();
  }

  @override
  Future<void> setDone(String userId, String taskId, bool isDone) {
    return _tasks(userId)
        .doc(taskId)
        .update({'isDone': isDone, 'updatedAt': FieldValue.serverTimestamp()})
        .orQueuedOffline();
  }

  @override
  Future<void> deleteTask(String userId, String taskId) =>
      _tasks(userId).doc(taskId).delete().orQueuedOffline();
}
