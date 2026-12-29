import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/story_action.dart';
import '../services/command_parser.dart';
import '../services/project_store.dart';
import '../theme/app_theme.dart';
import 'studio_screen.dart';

class CommandsScreen extends StatefulWidget {
  const CommandsScreen({super.key});

  @override
  State<CommandsScreen> createState() => _CommandsScreenState();
}

class _CommandsScreenState extends State<CommandsScreen> {
  final _input = TextEditingController();
  List<Project> _projects = [];
  Project? _project;
  List<StoryAction> _preview = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final projects = await ProjectStore().load();
    setState(() {
      _projects = projects;
      _project = projects.isNotEmpty ? projects.first : null;
    });
  }

  void _parse() {
    if (_project == null) return;
    setState(() {
      _preview = CommandParser.parse(_input.text, _project!.characters);
    });
    if (_preview.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('ما فهمت الحركة، جرب: امشي ثم اشرب ثم قول السلام عليكم')),
      );
    }
  }

  Future<void> _addToStory() async {
    if (_project == null || _preview.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final key = 'hikawati_actions_${_project!.id}';
    final raw = prefs.getString(key);
    final existing = raw == null
        ? <StoryAction>[]
        : (jsonDecode(raw) as List)
            .map((e) => StoryAction.fromJson(Map<String, dynamic>.from(e)))
            .toList();
    existing.addAll(_preview);
    await prefs.setString(
        key, jsonEncode(existing.map((a) => a.toJson()).toList()));
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StudioScreen(project: _project!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('استديو الأوامر الذكية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_projects.isEmpty)
            const Text(
              'اعمل قصة أول من الرئيسية، وبعدها تعال هنا اكتب أوامرك.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.7),
            )
          else ...[
            const Text('القصة',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _projects.map((p) {
                return ChoiceChip(
                  label: Text(p.title),
                  selected: _project?.id == p.id,
                  selectedColor: AppColors.primary,
                  onSelected: (_) => setState(() {
                    _project = p;
                    _preview = [];
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('اكتب الحكاية بالعربي',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _input,
              maxLines: 4,
              decoration: InputDecoration(
                hintText:
                    'مثال: الرجل يمشي، ثم يشرب، ثم يقول السلام عليكم، ثم يضحك',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _parse,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('حولها لحركات'),
              ),
            ),
            if (_preview.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text('الحركات الفهمتها',
                  style:
                      TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._preview.asMap().entries.map((e) {
                final a = e.value;
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryDark,
                      child: Text('${e.key + 1}',
                          style: const TextStyle(color: AppColors.gold)),
                    ),
                    title: Text('${a.character}: ${a.type.label}'),
                    subtitle: a.text.isEmpty ? null : Text(a.text),
                  ),
                );
              }),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _addToStory,
                  icon: const Icon(Icons.movie),
                  label: const Text('أضفها وافتح الاستديو'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
