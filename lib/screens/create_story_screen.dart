import 'package:flutter/material.dart';

import '../models/project.dart';
import '../services/project_store.dart';
import '../theme/app_theme.dart';

class CreateStoryScreen extends StatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final _title = TextEditingController();
  final _store = ProjectStore();
  String _scene = 'حوش';
  final Set<String> _characters = {'رجل'};
  bool _saving = false;

  static const _scenes = ['حوش', 'دكان', 'سوق', 'نيل', 'مكتب', 'مدرسة'];
  static const _allCharacters = ['رجل', 'سيدة', 'شاب', 'بنت', 'طفل', 'كبير سن'];

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) {
      _msg('اكتب اسم القصة أول');
      return;
    }
    if (_characters.isEmpty) {
      _msg('اختار شخصية واحدة على الأقل');
      return;
    }
    setState(() => _saving = true);
    final Project project = await _store.add(
      title: title,
      scene: _scene,
      characters: _characters.toList(),
    );
    if (!mounted) return;
    Navigator.pop(context, project);
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('قصة جديدة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('اسم القصة',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _title,
            decoration: InputDecoration(
              hintText: 'مثال: حكاية الزير',
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('المشهد',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _scenes.map((s) {
              return ChoiceChip(
                label: Text(s),
                selected: _scene == s,
                selectedColor: AppColors.primary,
                onSelected: (_) => setState(() => _scene = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('الشخصيات',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allCharacters.map((c) {
              return FilterChip(
                label: Text(c),
                selected: _characters.contains(c),
                selectedColor: AppColors.primary,
                onSelected: (on) => setState(() {
                  on ? _characters.add(c) : _characters.remove(c);
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(_saving ? 'بحفظ...' : 'احفظ وابدأ'),
            ),
          ),
        ],
      ),
    );
  }
}
