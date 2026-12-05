import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../models/quote.dart';
import '../providers/auth_provider.dart';
import '../providers/habit_provider.dart';
import '../providers/settings_provider.dart';
import '../services/quote_service.dart';
import '../utils/habit_icons.dart';
import 'habit_form_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Quote> _quoteFuture;

  @override
  void initState() {
    super.initState();
    _quoteFuture = QuoteService().fetchQuote();
  }

  void _refreshQuote() {
    setState(() {
      _quoteFuture = QuoteService().fetchQuote();
    });
  }

  Future<void> _openForm({Habit? habit}) async {
    final provider = context.read<HabitProvider>();
    final result = await Navigator.push<Habit>(
      context,
      MaterialPageRoute(builder: (_) => HabitFormScreen(habit: habit)),
    );
    if (result == null) return;
    if (habit == null) {
      await provider.addHabit(result);
    } else {
      await provider.updateHabit(result);
    }
  }

  Future<bool> _confirmDelete(Habit habit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.title}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final habits = context.watch<HabitProvider>();
    final auth = context.watch<AuthProvider>();
    final savedName = context.watch<SettingsProvider>().userName;
    final name = savedName.isNotEmpty ? savedName : auth.displayName;

    return Scaffold(
      appBar: AppBar(
        title: Text(name.isEmpty ? 'Smart Habit Tracker' : 'Hi, $name 👋'),
        actions: [
          if (auth.available)
            habits.syncing
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Tooltip(
                    message: habits.cloudActive
                        ? 'Backed up to cloud'
                        : 'Guest mode (local only)',
                    child: Icon(habits.cloudActive
                        ? Icons.cloud_done
                        : Icons.cloud_off),
                  ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add habit'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildQuoteCard(),
            _buildProgress(habits),
            Expanded(child: _buildList(habits)),
          ],
        ),
      ),
    );
  }

  // REST API section: loading / success / error states
  Widget _buildQuoteCard() {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Quote>(
          future: _quoteFuture,
          builder: (context, snapshot) {
            Widget content;
            if (snapshot.connectionState != ConnectionState.done) {
              content = const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              content = const Text('Could not load the daily quote. '
                  'Check your internet connection.');
            } else {
              final q = snapshot.data!;
              content = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('“${q.text}”',
                      style: const TextStyle(
                          fontSize: 15, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 6),
                  Text('— ${q.author}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              );
            }
            return Row(
              children: [
                const Icon(Icons.format_quote),
                const SizedBox(width: 12),
                Expanded(child: content),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _refreshQuote,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgress(HabitProvider habits) {
    final value = habits.total == 0 ? 0.0 : habits.doneCount / habits.total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Today: ${habits.doneCount} / ${habits.total} done',
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          LinearProgressIndicator(value: value, minHeight: 8),
        ],
      ),
    );
  }

  Widget _buildList(HabitProvider habits) {
    if (habits.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (habits.habits.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('No habits yet.\nTap "Add habit" to start!',
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: habits.addSamples,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Add sample habits'),
            ),
          ],
        ),
      );
    }

    final cs = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 90),
      itemCount: habits.habits.length,
      itemBuilder: (context, index) {
        final habit = habits.habits[index];
        return Dismissible(
          key: ValueKey(habit.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _confirmDelete(habit),
          onDismissed: (_) => habits.deleteHabit(habit.id),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            color: Colors.red,
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  habit.isDone ? cs.primary : cs.surfaceContainerHighest,
              child: Icon(
                HabitIcons.byIndex(habit.iconIndex),
                color: habit.isDone ? cs.onPrimary : cs.onSurfaceVariant,
              ),
            ),
            title: Text(
              habit.title,
              style: TextStyle(
                decoration:
                    habit.isDone ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(habit.description.isEmpty
                ? habit.category
                : '${habit.category} • ${habit.description}'),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Checkbox(
                  value: habit.isDone,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) => habits.toggleDone(habit),
                ),
                Text(habit.isDone ? 'Done' : 'Not done',
                    style: const TextStyle(fontSize: 10)),
              ],
            ),
            onTap: () => _openForm(habit: habit),
          ),
        );
      },
    );
  }
}
