import 'package:flutter/material.dart';

import '../models/project.dart';
import '../services/project_store.dart';
import '../theme/app_theme.dart';
import 'studio_screen.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _store = ProjectStore();
  late Future<List<Project>> _future;

  @override
  void initState() {
    super.initState();
    _future = _store.load();
  }

  void _reload() => setState(() => _future = _store.load());

  Future<void> _delete(Project project) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('حذف القصة؟'),
        content: Text('حتحذف "${project.title}" نهائياً.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('احذف',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _store.delete(project.id);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مشاريعي')),
      body: FutureBuilder<List<Project>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final projects = snapshot.data!;
          if (projects.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'لسه ما عندك قصص.\nارجع للرئيسية واضغط "ابدأ قصة جديدة".',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textSecondary, height: 1.7),
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final p = projects[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryDark,
                    child: Icon(Icons.movie, color: AppColors.gold),
                  ),
                  title: Text(p.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 17)),
                  subtitle: Text(
                      'المشهد: ${p.scene}\nالشخصيات: ${p.characters.join('، ')}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    onPressed: () => _delete(p),
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.danger),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => StudioScreen(project: p)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
