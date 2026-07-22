import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/course.dart';
import '../theme/app_theme.dart';
import '../widgets/attendance_ring.dart';
import '../widgets/common_widgets.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);
    final trackColor = theme.brightness == Brightness.light ? const Color(0xFFEDEAE0) : AppColors.inkDarkSurfaceAlt;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCourseSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Add course'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                AttendanceRing(
                  percentage: appState.overallAttendancePercent,
                  size: 96,
                  color: appState.overallAttendancePercent < 75 ? AppColors.coral : AppColors.sage,
                  trackColor: trackColor,
                  center: Text(
                    '${appState.overallAttendancePercent.toStringAsFixed(0)}%',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Overall attendance', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        appState.overallAttendancePercent < 75
                            ? 'You\'re below the 75% requirement. Prioritize your at-risk courses.'
                            : 'You\'re comfortably above the 75% requirement. Nice consistency.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(title: 'Your courses'),
          const SizedBox(height: 12),
          if (appState.courses.isEmpty)
            const EmptyState(icon: Icons.school_outlined, title: 'No courses yet', subtitle: 'Tap "Add course" to start tracking attendance.')
          else
            ...appState.courses.map((c) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(18)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          AttendanceRing(
                            percentage: c.percentage,
                            size: 56,
                            strokeWidth: 6,
                            color: c.isAtRisk ? AppColors.coral : AppColors.subjectTags[c.colorIndex % AppColors.subjectTags.length],
                            trackColor: trackColor,
                            center: Text('${c.percentage.toStringAsFixed(0)}', style: theme.textTheme.labelSmall),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: theme.textTheme.titleMedium),
                                Text('${c.code} · ${c.attended}/${c.total} classes', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                              ],
                            ),
                          ),
                          if (c.isAtRisk) const Padding(padding: EdgeInsets.only(right: 4), child: TagChip(label: 'AT RISK', color: AppColors.coral)),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: AppColors.slate, size: 20),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showCourseSheet(context, existing: c);
                              } else if (value == 'delete') {
                                _confirmDelete(context, c);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit course')),
                              PopupMenuItem(value: 'delete', child: Text('Delete course')),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => appState.markAttendance(c.id, present: false),
                              icon: const Icon(Icons.close, size: 16, color: AppColors.coral),
                              label: const Text('Absent'),
                              style: OutlinedButton.styleFrom(foregroundColor: AppColors.coral, side: const BorderSide(color: AppColors.coral)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => appState.markAttendance(c.id, present: true),
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Present'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.sage, foregroundColor: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Course course) {
    final appState = context.read<AppState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text('This removes "${course.name}" and its attendance history. This can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              appState.deleteCourse(course.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
  }

  void _showCourseSheet(BuildContext context, {Course? existing}) {
    final appState = context.read<AppState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final codeCtrl = TextEditingController(text: existing?.code ?? '');
    int colorIndex = existing != null
        ? existing.colorIndex % AppColors.subjectTags.length
        : appState.courses.length % AppColors.subjectTags.length;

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
                Text(existing == null ? 'Add course' : 'Edit course', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 18),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Course name', hintText: 'e.g. Data Structures')),
                const SizedBox(height: 14),
                TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Course code', hintText: 'e.g. CSC 210')),
                const SizedBox(height: 14),
                Text('Color tag', style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(AppColors.subjectTags.length, (i) {
                    final selected = i == colorIndex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setSheetState(() => colorIndex = i),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.subjectTags[i],
                            shape: BoxShape.circle,
                            border: selected ? Border.all(color: Colors.black87, width: 2) : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty || codeCtrl.text.trim().isEmpty) return;
                      if (existing == null) {
                        appState.addCourse(nameCtrl.text.trim(), codeCtrl.text.trim(), colorIndex);
                      } else {
                        appState.editCourse(existing.id, name: nameCtrl.text.trim(), code: codeCtrl.text.trim(), colorIndex: colorIndex);
                      }
                      Navigator.pop(ctx);
                    },
                    child: Text(existing == null ? 'Add course' : 'Save changes'),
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
