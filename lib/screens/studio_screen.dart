import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/story_action.dart';
import '../services/photo_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/character_puppet.dart';
import '../widgets/scene_canvas.dart';

class StudioScreen extends StatefulWidget {
  final Project project;
  const StudioScreen({super.key, required this.project});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  final _voice = VoiceService();
  List<StoryAction> _actions = [];
  int _index = 0;
  bool _playing = false;
  String? _photoPath;

  String get _key => 'hikawati_actions_${widget.project.id}';
  String get _photoKey => 'hikawati_photo_${widget.project.id}';

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && _playing) {
          _next();
        }
      });
    _load();
  }

  @override
  void dispose() {
    _voice.stop();
    _anim.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    setState(() => _photoPath = prefs.getString(_photoKey));
    if (raw == null) return;
    final list = jsonDecode(raw) as List;
    setState(() {
      _actions = list
          .map((e) => StoryAction.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_actions.map((a) => a.toJson()).toList()));
  }

  Future<void> _pickPhoto() async {
    final path = await PhotoService().pickAndSave(widget.project.id);
    if (path == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_photoKey, path);
    setState(() => _photoPath = path);
    _msg('بقيت انت بطل الحكاية');
  }

  StoryAction? get _current =>
      _actions.isEmpty ? null : _actions[_index.clamp(0, _actions.length - 1)];

  void _speakCurrent() {
    final c = _current;
    if (c != null && c.text.isNotEmpty) {
      _voice.speak(c.character, c.text);
    }
  }

  void _playPause() {
    if (_actions.isEmpty) {
      _msg('أضف حركة أول من زر +');
      return;
    }
    setState(() => _playing = !_playing);
    if (_playing) {
      _anim.duration =
          Duration(milliseconds: (_current!.duration * 1000).round());
      _anim.forward(from: _anim.value >= 1 ? 0 : _anim.value);
      _speakCurrent();
    } else {
      _anim.stop();
      _voice.stop();
    }
  }

  void _next() {
    if (_index >= _actions.length - 1) {
      setState(() {
        _playing = false;
        _index = 0;
      });
      _anim.reset();
      _msg('خلصت الحكاية');
      return;
    }
    setState(() => _index++);
    _anim.duration =
        Duration(milliseconds: (_current!.duration * 1000).round());
    _anim.forward(from: 0);
    _speakCurrent();
  }

  void _restart() {
    setState(() {
      _index = 0;
      _playing = false;
    });
    _anim.reset();
    _voice.stop();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addAction() async {
    var character = widget.project.characters.first;
    var type = ActionType.walk;
    final textCtrl = TextEditingController();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('حركة جديدة',
                    style:
                        TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: widget.project.characters.map((c) {
                    return ChoiceChip(
                      label: Text(c),
                      selected: character == c,
                      selectedColor: AppColors.primary,
                      onSelected: (_) => setSheet(() => character = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ActionType.values.map((t) {
                    return ChoiceChip(
                      label: Text(t.label),
                      selected: type == t,
                      selectedColor: AppColors.primary,
                      onSelected: (_) => setSheet(() => type = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: textCtrl,
                  decoration: InputDecoration(
                    hintText: 'كلام الشخصية (اختياري)',
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('أضف الحركة'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      setState(() {
        _actions.add(StoryAction(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          character: character,
          type: type,
          text: textCtrl.text.trim(),
          duration: type == ActionType.talk ? 3 : 2,
        ));
      });
      await _save();
    }
    textCtrl.dispose();
  }

  Widget _character(String character, ActionType action, double phase) {
    return SizedBox(
      width: 110,
      height: 190,
      child: Stack(
        children: [
          CharacterPuppet(
            character: character,
            action: action,
            phase: phase,
          ),
          if (_photoPath != null && File(_photoPath!).existsSync())
            Positioned(
              top: 16,
              left: 32,
              child: ClipOval(
                child: Image.file(
                  File(_photoPath!),
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.title),
        actions: [
          IconButton(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.add_a_photo),
            tooltip: 'صورتك',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.gold,
        foregroundColor: Colors.black,
        onPressed: _addAction,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SceneCanvas(scene: widget.project.scene),
                AnimatedBuilder(
                  animation: _anim,
                  builder: (context, _) {
                    final phase = _anim.value;
                    final action = current?.type ?? ActionType.stand;
                    final character = current?.character ??
                        widget.project.characters.first;
                    var left = 0.38;
                    if (action == ActionType.walk ||
                        action == ActionType.enter) {
                      left = 0.05 + phase * 0.45;
                    } else if (action == ActionType.exit) {
                      left = 0.45 + phase * 0.55;
                    }
                    return Stack(
                      children: [
                        Positioned(
                          left: MediaQuery.of(context).size.width * left,
                          bottom: 8,
                          child: _character(character, action, phase),
                        ),
                        if (current != null && current.text.isNotEmpty)
                          Positioned(
                            top: 14,
                            right: 16,
                            left: 16,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  current.text,
                                  style: const TextStyle(
                                      color: Colors.black, fontSize: 16),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _restart,
                  icon: const Icon(Icons.replay),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _playPause,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  label: Text(_playing ? 'إيقاف' : 'شغل الحكاية'),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: _actions.isEmpty
                ? const Center(
                    child: Text(
                      'الخط الزمني فاضي.\nاضغط + وأضف أول حركة،\nواضغط علامة الكاميرا فوق عشان صورتك تبقى البطل.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.textSecondary, height: 1.7),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    itemCount: _actions.length,
                    itemBuilder: (context, i) {
                      final a = _actions[i];
                      return Card(
                        color: i == _index && _playing
                            ? AppColors.surfaceLight
                            : AppColors.surface,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primaryDark,
                            child: Text('${i + 1}',
                                style:
                                    const TextStyle(color: AppColors.gold)),
                          ),
                          title: Text('${a.character}: ${a.type.label}'),
                          subtitle:
                              a.text.isEmpty ? null : Text(a.text),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.danger),
                            onPressed: () async {
                              setState(() => _actions.removeAt(i));
                              await _save();
                            },
                          ),
                          onTap: () {
                            setState(() => _index = i);
                            _anim.reset();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
