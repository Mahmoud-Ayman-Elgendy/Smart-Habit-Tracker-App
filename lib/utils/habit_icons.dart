import 'package:flutter/material.dart';

class IconOption {
  final String label;
  final IconData icon;
  const IconOption(this.label, this.icon);
}

class HabitIcons {
  static const List<IconOption> all = [
    IconOption('Water', Icons.water_drop),
    IconOption('Workout', Icons.fitness_center),
    IconOption('Reading', Icons.menu_book),
    IconOption('Sleep', Icons.bedtime),
    IconOption('Meditation', Icons.self_improvement),
    IconOption('Running', Icons.directions_run),
    IconOption('Food', Icons.restaurant),
    IconOption('Coding', Icons.code),
    IconOption('Saving', Icons.savings),
    IconOption('Music', Icons.music_note),
    IconOption('Cleaning', Icons.cleaning_services),
    IconOption('Medicine', Icons.medication),
    IconOption('Study', Icons.school),
    IconOption('Work', Icons.work),
  ];

  static IconData byIndex(int i) => all[i.clamp(0, all.length - 1)].icon;
}
