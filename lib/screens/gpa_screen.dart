import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class GpaScreen extends StatelessWidget {
  const GpaScreen({super.key});

  Color _gpaColor(double gpa) {
    if (gpa >= 4.5) return AppColors.sage;
    if (gpa >= 3.5) return AppColors.amber;
    return AppColors.coral;
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('GPA Calculator')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEntrySheet(context),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            width: double.infinity,
            decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
            child: Column(
              children: [
                Text('CURRENT GPA', style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70)),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: appState.gpa),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => Text(
                    value.toStringAsFixed(2),
                    style: theme.textTheme.displayLarge?.copyWith(color: _gpaColor(appState.gpa), fontSize: 48),
                  ),
                ),
                const SizedBox(height: 4),
                Text('on a 5.0 scale · ${appState.gpaEntries.length} courses', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(title: 'Courses'),
          const SizedBox(height: 12),
          if (appState.gpaEntries.isEmpty)
            const EmptyState(icon: Icons.school_outlined, title: 'No courses yet', subtitle: 'Add a course grade to calculate your GPA.')
          else
            ...appState.gpaEntries.map((e) => Dismissible(
                  key: ValueKey(e.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => appState.removeGpaEntry(e.id),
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
                        CircleAvatar(
                          backgroundColor: _gpaColor(e.gradePoint).withOpacity(0.16),
                          child: Text(e.grade, style: TextStyle(color: _gpaColor(e.gradePoint), fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.course, style: theme.textTheme.titleMedium),
                              Text('${e.creditUnits.toStringAsFixed(0)} units', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                            ],
                          ),
                        ),
                        Text(e.qualityPoints.toStringAsFixed(1), style: theme.textTheme.labelLarge),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  void _showAddEntrySheet(BuildContext context) {
    final appState = context.read<AppState>();
    final courseCtrl = TextEditingController();
    final unitsCtrl = TextEditingController(text: '3');
    String grade = 'A';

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
                Text('Add course', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 18),
                TextField(controller: courseCtrl, decoration: const InputDecoration(labelText: 'Course code', hintText: 'e.g. COS 202')),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: unitsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Credit units'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: grade,
                        decoration: const InputDecoration(labelText: 'Grade'),
                        items: ['A', 'B', 'C', 'D', 'E', 'F'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                        onChanged: (v) => setSheetState(() => grade = v ?? 'A'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final units = double.tryParse(unitsCtrl.text) ?? 0;
                      if (courseCtrl.text.trim().isEmpty || units <= 0) return;
                      appState.addGpaEntry(courseCtrl.text.trim(), units, grade);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Add course'),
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
