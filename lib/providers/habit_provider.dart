import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/habit.dart';
import '../services/cloud_service.dart';

/// SQLite is the local store (works offline, per user).
/// Firestore is the cloud copy for logged-in users.
class HabitProvider extends ChangeNotifier {
  HabitProvider({required this.cloudEnabled});

  final bool cloudEnabled;
  final DatabaseHelper _db = DatabaseHelper.instance;
  final CloudService _cloud = CloudService();

  String? _userId;
  List<Habit> _habits = [];
  bool _loading = true;
  bool _syncing = false;
  String? syncError;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get loading => _loading;
  bool get syncing => _syncing;
  int get doneCount => _habits.where((h) => h.isDone).length;
  int get total => _habits.length;

  String get _uid => _userId ?? 'guest';
  bool get cloudActive => cloudEnabled && _uid != 'guest';

  /// Called whenever the logged-in user changes.
  void setUser(String uid) {
    if (uid == _userId) return;
    _userId = uid;
    Future.microtask(_loadLocal);
  }

  Future<void> _loadLocal() async {
    final uid = _uid;
    _loading = true;
    notifyListeners();
    final list = await _db.getAll(uid);
    if (uid != _uid) return;
    _habits = list;
    _loading = false;
    notifyListeners();
    if (cloudActive) await sync();
  }

  Future<void> _reload() async {
    final uid = _uid;
    final list = await _db.getAll(uid);
    if (uid != _uid) return;
    _habits = list;
    notifyListeners();
  }

  /// Pull habits from Firestore, push local-only ones.
  Future<void> sync() async {
    if (!cloudActive || _syncing) return;
    final uid = _uid;
    _syncing = true;
    syncError = null;
    notifyListeners();
    try {
      final remote = await _cloud.fetch(uid);
      final local = await _db.getAll(uid);
      final remoteIds = remote.map((h) => h.id).toSet();
      for (final h in remote) {
        await _db.upsert(uid, h);
      }
      for (final h in local) {
        if (!remoteIds.contains(h.id)) _push(uid, h);
      }
    } catch (_) {
      syncError = 'Could not sync. Check your internet connection.';
    }
    _syncing = false;
    if (uid == _uid) await _reload();
    notifyListeners();
  }

  void _push(String uid, Habit h) {
    if (!cloudActive) return;
    // Not awaited: Firestore queues writes while offline.
    _cloud.upsert(uid, h).catchError((_) {});
  }

  Future<void> addHabit(Habit habit) async {
    final uid = _uid;
    await _db.upsert(uid, habit);
    await _reload();
    _push(uid, habit);
  }

  Future<void> updateHabit(Habit habit) => addHabit(habit);

  Future<void> deleteHabit(String id) async {
    final uid = _uid;
    // Remove from the list first so a dismissed row leaves the tree at once.
    _habits = _habits.where((h) => h.id != id).toList();
    notifyListeners();
    await _db.delete(uid, id);
    if (cloudActive) _cloud.delete(uid, id).catchError((_) {});
  }

  Future<void> toggleDone(Habit habit) async {
    final uid = _uid;
    final updated = habit.copyWith(isDone: !habit.isDone);
    _habits = [for (final h in _habits) h.id == updated.id ? updated : h];
    notifyListeners();
    await _db.upsert(uid, updated);
    _push(uid, updated);
  }

  Future<void> addSamples() async {
    const samples = [
      ('Drink 2L of water', 'Health', 0),
      ('Read 10 pages', 'Study', 2),
      ('Morning workout', 'Sport', 1),
      ('Sleep before 11 PM', 'Health', 3),
    ];
    for (final s in samples) {
      await addHabit(Habit(
        id: Habit.newId(),
        title: s.$1,
        category: s.$2,
        iconIndex: s.$3,
        createdAt: DateTime.now().toIso8601String(),
      ));
    }
  }
}
