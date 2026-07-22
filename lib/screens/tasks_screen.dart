import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/task_item.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('New task'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Progress', style: theme.textTheme.titleMedium),
                    Text('${appState.completedTasks.length}/${appState.tasks.length} done', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: appState.taskCompletionRate),
                    duration: const Duration(milliseconds: 700),
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: theme.brightness == Brightness.light ? const Color(0xFFEDEAE0) : AppColors.inkDarkSurfaceAlt,
                      valueColor: const AlwaysStoppedAnimation(AppColors.sage),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(title: 'Pending (${appState.pendingTasks.length})'),
          const SizedBox(height: 12),
          if (appState.pendingTasks.isEmpty)
            const EmptyState(icon: Icons.celebration_outlined, title: 'Nothing pending', subtitle: 'Add a task to get started.')
          else
            ...appState.pendingTasks.asMap().entries.map((entry) => _TaskCard(task: entry.value, index: entry.key)),
          const SizedBox(height: 22),
          if (appState.completedTasks.isNotEmpty) ...[
            SectionHeader(title: 'Completed (${appState.completedTasks.length})'),
            const SizedBox(height: 12),
            ...appState.completedTasks.asMap().entries.map((entry) => _TaskCard(task: entry.value, index: entry.key)),
          ],
        ],
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    final appState = context.read<AppState>();
    final titleCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    DateTime dueDate = DateTime.now().add(const Duration(days: 1));
    Priority priority = Priority.medium;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('New assignment', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 18),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title', hintText: 'e.g. Submit lab report')),
                const SizedBox(height: 14),
                TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'Subject / course code', hintText: 'e.g. INS 204')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: Text('${dueDate.day}/${dueDate.month}/${dueDate.year}'),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: dueDate,
                            firstDate: DateTime.now().subtract(const Duration(days: 1)),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) setSheetState(() => dueDate = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<Priority>(
                        value: priority,
                        decoration: const InputDecoration(labelText: 'Priority'),
                        items: Priority.values
                            .map((p) => DropdownMenuItem(value: p, child: Text(p.name[0].toUpperCase() + p.name.substring(1))))
                            .toList(),
                        onChanged: (v) => setSheetState(() => priority = v ?? Priority.medium),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty || subjectCtrl.text.trim().isEmpty) return;
                      appState.addTask(titleCtrl.text.trim(), subjectCtrl.text.trim(), dueDate, priority);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Add task'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskItem task;
  final int index;
  const _TaskCard({required this.task, required this.index});

  Color get _priorityColor {
    switch (task.priority) {
      case Priority.high:
        return AppColors.coral;
      case Priority.medium:
        return AppColors.amber;
      case Priority.low:
        return AppColors.sage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final theme = Theme.of(context);
    // Alternate a very slight rotation for a handmade, index-card feel —
    // the notebook motif carried from the auth screen.
    final angle = (index.isEven ? -0.008 : 0.008);

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => appState.deleteTask(task.id),
      child: Transform.rotate(
        angle: angle,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            border: Border(left: BorderSide(color: _priorityColor, width: 4)),
          ),
          child: Row(
            children: [
              Checkbox(
                value: task.completed,
                activeColor: AppColors.sage,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                onChanged: (_) => appState.toggleTask(task.id),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                        color: task.completed ? AppColors.slate : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('${task.subject} · due ${task.dueDate.day}/${task.dueDate.month}', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                  ],
                ),
              ),
              if (task.isOverdue) const TagChip(label: 'OVERDUE', color: AppColors.coral),
            ],
          ),
        ),
      ),
    );
  }
}
