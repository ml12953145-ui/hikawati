import 'package:flutter/material.dart';

import '../models/episodes.dart';
import '../models/story_action.dart';
import '../models/templates.dart';
import '../theme/app_theme.dart';

class TemplatesScreen extends StatelessWidget {
  const TemplatesScreen({super.key});

  String _durationLabel(List<StoryAction> actions) {
    final total = actions.fold<double>(0, (sum, a) => sum + a.duration);
    final m = total ~/ 60;
    final s = (total % 60).round();
    return m == 0 ? '$s ثانية' : '$m دقيقة و $s ثانية';
  }

  @override
  Widget build(BuildContext context) {
    final episodes = allEpisodes();
    final genres = <String>{};
    for (final t in templates) {
      genres.add(t.genre);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('القوالب والحلقات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const Text(
            'اختار قالب يبدأ ليك الحلقة، وبعدها عدل عليها براحتك: زيد مشاهد، غير الكلام، غير الشخصيات.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.7),
          ),
          const SizedBox(height: 20),
          const Text('حلقات كاملة جاهزة',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          for (final ep in episodes)
            Card(
              color: AppColors.surface,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.gold,
                  child: Icon(Icons.movie, color: Colors.black),
                ),
                title: Text(ep.title),
                subtitle: Text(
                    '${ep.description}\n${ep.actions.length} حركة • ${ep.totalLabel}'),
                isThreeLine: true,
                trailing: const Icon(Icons.add_circle, color: AppColors.gold),
                onTap: () => Navigator.pop(context, ep.actions),
              ),
            ),
          for (final genre in genres) ...[
            const SizedBox(height: 24),
            Text(genre,
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            for (final t in templates.where((t) => t.genre == genre))
              Card(
                color: AppColors.surface,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryDark,
                    child: Text(t.title.characters.first,
                        style: const TextStyle(color: AppColors.gold)),
                  ),
                  title: Text(t.title),
                  subtitle: Text(t.description),
                  trailing:
                      const Icon(Icons.add_circle, color: AppColors.primary),
                  onTap: () {
                    final actions = t.build();
                    Navigator.pop(context, actions);
                  },
                ),
              ),
          ],
          const SizedBox(height: 16),
          Text(
            'عدد القوالب: ${templates.length} قالب في ${genres.length} نوع',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
