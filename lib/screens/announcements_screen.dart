import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  String _filter = 'All';

  Color _categoryColor(String category) {
    switch (category) {
      case 'Exam':
        return AppColors.coral;
      case 'Class':
        return AppColors.amber;
      case 'Event':
        return AppColors.sage;
      default:
        return const Color(0xFF5C7AEA);
    }
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);
    final categories = ['All', 'School', 'Class', 'Event', 'Exam'];
    final filtered = _filter == 'All' ? appState.announcements : appState.announcements.where((a) => a.category == _filter).toList();
    final canPost = appState.profile.canPostAnnouncements;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        actions: [
          if (canPost)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TagChip(label: appState.profile.role.toUpperCase(), color: AppColors.amber),
            ),
        ],
      ),
      floatingActionButton: canPost
          ? FloatingActionButton.extended(
              onPressed: () => _showComposeSheet(context),
              icon: const Icon(Icons.campaign_outlined),
              label: const Text('Post'),
            )
          : null,
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final cat = categories[i];
                final selected = cat == _filter;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = cat),
                  labelStyle: theme.textTheme.labelLarge?.copyWith(color: selected ? Colors.white : null),
                  selectedColor: AppColors.ink,
                  backgroundColor: theme.cardTheme.color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyState(icon: Icons.inbox_outlined, title: 'No announcements', subtitle: 'Nothing here yet for this category.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 90),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final a = filtered[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: theme.cardTheme.color, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TagChip(label: a.category, color: _categoryColor(a.category)),
                                Row(
                                  children: [
                                    Text(_relativeTime(a.postedAt), style: theme.textTheme.labelSmall?.copyWith(color: AppColors.slate)),
                                    if (canPost) ...[
                                      const SizedBox(width: 4),
                                      InkWell(
                                        onTap: () => _confirmDelete(context, a.id),
                                        child: const Padding(
                                          padding: EdgeInsets.all(4),
                                          child: Icon(Icons.delete_outline, size: 16, color: AppColors.slate),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(a.title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(a.body, style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                            const SizedBox(height: 8),
                            Text('— ${a.postedBy}', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.slate)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id) {
    final appState = context.read<AppState>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete announcement?'),
        content: const Text('This removes it for every student. This can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              appState.deleteAnnouncement(id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.coral)),
          ),
        ],
      ),
    );
  }

  void _showComposeSheet(BuildContext context) {
    final appState = context.read<AppState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String category = 'School';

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
                Text('New announcement', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('Posted as ${appState.profile.name} · visible to every student', style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.slate)),
                const SizedBox(height: 18),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 14),
                TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Details')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: ['School', 'Class', 'Event', 'Exam'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSheetState(() => category = v ?? 'School'),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                      appState.postAnnouncement(titleCtrl.text.trim(), bodyCtrl.text.trim(), category);
                      Navigator.pop(ctx);
                    },
                    child: const Text('Post to all students'),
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
