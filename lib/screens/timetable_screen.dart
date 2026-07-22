import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/timetable_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Timetable')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddClassSheet(context),
        child: const Icon(Icons.add),
      ),
      body: appState.timetable.isEmpty
          ? const EmptyState(icon: Icons.calendar_view_week_outlined, title: 'No classes yet', subtitle: 'Tap + to build your weekly timetable.')
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
              children: days.map((day) {
                final entries = appState.timetable.where((e) => e.day == day).toList()
                  ..sort((a, b) => a.startTime.compareTo(b.startTime));
                if (entries.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_fullDay(day), style: theme.textTheme.titleLarge),
                      const SizedBox(height: 10),
                      ...entries.map((e) => Dismissible(
                            key: ValueKey(e.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => appState.removeTimetableEntry(e.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(14)),
                              child: const Icon(Icons.delete_outline, color: Colors.white),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(14)),
                              child: Row(
                                children: [
                                  SubjectTab(color: AppColors.subjectTags[e.colorIndex % AppColors.subjectTags.length]),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e.course, style: theme.textTheme.titleMedium),
                                        Text(e.room, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                                      ],
                                    ),
                                  ),
                                  Text('${e.startTime} – ${e.endTime}', style: theme.textTheme.labelLarge),
                                ],
                              ),
                            ),
                          )),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  String _fullDay(String short) {
    const map = {'Mon': 'Monday', 'Tue': 'Tuesday', 'Wed': 'Wednesday', 'Thu': 'Thursday', 'Fri': 'Friday'};
    return map[short] ?? short;
  }

  void _showAddClassSheet(BuildContext context) {
    final appState = context.read<AppState>();
    final courseCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    String day = 'Mon';
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 10, minute: 0);
    int colorIndex = 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Theme.of(ctx).scaffoldBackgroundColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add class', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 18),
                TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: 'Course', hintText: 'e.g. INS 204')),
                const SizedBox(height: 14),
                TextField(controller: roomCtrl, decoration: const InputDecoration(labelText: 'Room', hintText: 'e.g. LT 2')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: day,
                  decoration: const InputDecoration(labelText: 'Day'),
                  items: days.map((d) => DropdownMenuItem(value: d, child: Text(_fullDay(d)))).toList(),
                  onChanged: (v) => setSheetState(() => day = v ?? 'Mon'),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule, size: 16),
                        label: Text(start.format(ctx)),
                        onPressed: () async {
                          final picked = await showTimePicker(context: ctx, initialTime: start);
                          if (picked != null) setSheetState(() => start = picked);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule, size: 16),
                        label: Text(end.format(ctx)),
                        onPressed: () async {
                          final picked = await showTimePicker(context: ctx, initialTime: end);
                          if (picked != null) setSheetState(() => end = picked);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (courseCtrl.text.trim().isEmpty) return;
                      appState.addTimetableEntry(TimetableEntry(
                        id: DateTime.now().microsecondsSinceEpoch.toString(),
                        day: day,
                        startTime: '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}',
                        endTime: '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}',
                        course: courseCtrl.text.trim(),
                        room: roomCtrl.text.trim().isEmpty ? 'TBA' : roomCtrl.text.trim(),
                        colorIndex: appState.timetable.length,
                      ));
                      Navigator.pop(ctx);
                    },
                    child: const Text('Add to timetable'),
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
