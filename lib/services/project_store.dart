import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';

class ProjectStore {
  static const _key = 'hikawati_projects';

  Future<List<Project>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    final projects = list
        .map((e) => Project.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    projects.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return projects;
  }

  Future<void> saveAll(List<Project> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(projects.map((p) => p.toJson()).toList());
    await prefs.setString(_key, raw);
  }

  Future<Project> add({
    required String title,
    required String scene,
    required List<String> characters,
  }) async {
    final projects = await load();
    final project = Project(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      scene: scene,
      characters: characters,
      createdAt: DateTime.now(),
    );
    projects.add(project);
    await saveAll(projects);
    return project;
  }

  Future<void> delete(String id) async {
    final projects = await load();
    projects.removeWhere((p) => p.id == id);
    await saveAll(projects);
  }
}
