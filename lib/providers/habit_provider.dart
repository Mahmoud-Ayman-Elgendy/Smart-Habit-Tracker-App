import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/habit.dart';

class HabitProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Habit> _habits = [];
  bool _loading = true;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get loading => _loading;
  int get doneCount => _habits.where((h) => h.isDone).length;
  int get total => _habits.length;

  Future<void> loadHabits() async {
    _loading = true;
    notifyListeners();
    _habits = await _db.getAll();
    _loading = false;
    notifyListeners();
  }

  Future<void> addHabit(Habit habit) async {
    await _db.insert(habit);
    await loadHabits();
  }

  Future<void> updateHabit(Habit habit) async {
    await _db.update(habit);
    await loadHabits();
  }

  Future<void> deleteHabit(int id) async {
    await _db.delete(id);
    await loadHabits();
  }

  Future<void> toggleDone(Habit habit) async {
    await _db.update(habit.copyWith(isDone: !habit.isDone));
    await loadHabits();
  }
}
