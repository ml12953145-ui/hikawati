import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/voice_profile.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';

class VoiceScreen extends StatefulWidget {
  final Project project;
  const VoiceScreen({super.key, required this.project});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final _voice = VoiceService();
  Map<String, VoiceProfile> _profiles = {};
  late String _character;

  String get _key => 'hikawati_voices_${widget.project.id}';

  @override
  void initState() {
    super.initState();
    _character = widget.project.characters.first;
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    setState(() {
      _profiles = map.map(
        (k, v) => MapEntry(
            k, VoiceProfile.fromJson(Map<String, dynamic>.from(v as Map))),
      );
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_profiles.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  VoiceProfile get _current => _profiles[_character] ?? const VoiceProfile();

  void _update({String? dialect, String? tone}) {
    setState(() {
      _profiles[_character] = VoiceProfile(
        dialect: dialect ?? _current.dialect,
        tone: tone ?? _current.tone,
      );
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('أصوات الشخصيات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('الشخصية',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: widget.project.characters.map((c) {
              return ChoiceChip(
                label: Text(c),
                selected: _character == c,
                selectedColor: AppColors.primary,
                onSelected: (_) => setState(() => _character = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('اللهجة',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: VoiceCatalog.dialects.map((d) {
              return ChoiceChip(
                label: Text(d.name),
                selected: _current.dialect == d.name,
                selectedColor: AppColors.primary,
                onSelected: (_) => _update(dialect: d.name),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('طبقة الصوت',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: VoiceCatalog.tones.map((t) {
              return ChoiceChip(
                label: Text(t.name),
                selected: _current.tone == t.name,
                selectedColor: AppColors.gold,
                labelStyle: TextStyle(
                  color: _current.tone == t.name
                      ? Colors.black
                      : AppColors.textPrimary,
                ),
                onSelected: (_) => _update(tone: t.name),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _voice.speak(
                _character,
                'أهلاً بيكم في حكواتي، أنا $_character ودي حكايتي',
                profile: _current,
              ),
              icon: const Icon(Icons.volume_up),
              label: const Text('اسمع الصوت'),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'اختيارك بيتحفظ براهو لكل شخصية. لو اللهجة ما موجودة في تلفونك، الصوت بيرجع للعربي العام لحد ما تنزلها من إعدادات النطق.',
            style: TextStyle(color: AppColors.textSecondary, height: 1.7),
          ),
        ],
      ),
    );
  }
}
