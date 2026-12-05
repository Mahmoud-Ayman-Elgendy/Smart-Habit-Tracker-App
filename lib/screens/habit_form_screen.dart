import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../utils/habit_icons.dart';

class HabitFormScreen extends StatefulWidget {
  final Habit? habit; // null = add, not null = edit
  const HabitFormScreen({super.key, this.habit});

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  static const categories = ['General', 'Health', 'Study', 'Sport', 'Work'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late String _category;
  late int _iconIndex;

  bool get _isEdit => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.habit?.title ?? '');
    _descCtrl = TextEditingController(text: widget.habit?.description ?? '');
    _category = widget.habit?.category ?? categories.first;
    _iconIndex = widget.habit?.iconIndex ?? 0;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final habit = _isEdit
        ? widget.habit!.copyWith(
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category,
            iconIndex: _iconIndex,
          )
        : Habit(
            id: Habit.newId(),
            title: _titleCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            category: _category,
            iconIndex: _iconIndex,
            createdAt: DateTime.now().toIso8601String(),
          );

    Navigator.pop(context, habit); // return result to the previous screen
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit habit' : 'Add habit')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Drink 2L of water',
                    prefixIcon: Icon(Icons.check_circle_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the habit name';
                    }
                    if (value.trim().length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.notes),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value != null && value.trim().length > 100) {
                      return 'Keep it under 100 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownMenu<String>(
                  initialSelection: _category,
                  label: const Text('Category'),
                  expandedInsets: EdgeInsets.zero,
                  dropdownMenuEntries: categories
                      .map((c) => DropdownMenuEntry(value: c, label: c))
                      .toList(),
                  onSelected: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 20),
                const Text('Icon',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < HabitIcons.all.length; i++)
                      Tooltip(
                        message: HabitIcons.all[i].label,
                        child: GestureDetector(
                          onTap: () => setState(() => _iconIndex = i),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: i == _iconIndex
                                ? cs.primary
                                : cs.surfaceContainerHighest,
                            child: Icon(
                              HabitIcons.all[i].icon,
                              color: i == _iconIndex
                                  ? cs.onPrimary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(_isEdit ? 'Update' : 'Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
