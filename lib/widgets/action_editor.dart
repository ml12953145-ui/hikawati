import 'package:flutter/material.dart';

import '../models/story_action.dart';
import '../theme/app_theme.dart';

class ActionEditor extends StatefulWidget {
  final List<String> characters;
  final String defaultScene;
  final StoryAction? initial;
  const ActionEditor({
    super.key,
    required this.characters,
    this.defaultScene = 'حوش',
    this.initial,
  });

  @override
  State<ActionEditor> createState() => _ActionEditorState();
}

class _ActionEditorState extends State<ActionEditor> {
  late List<String> _allCharacters;
  late String _character;
  final Set<String> _others = {};
  ActionType _type = ActionType.walk;
  String _scene = 'حوش';
  String _prop = 'بدون';
  String _outfit = 'عادية';
  String _crowd = 'بدون';
  String _time = 'صباح';
  String _weather = 'صافي';
  String _camera = 'عادية';
  String _emotion = 'عادي';
  String _effect = 'بدون';
  String _sound = 'بدون';
  String _focus = '';
  double _seconds = 5;
  final _textCtrl = TextEditingController();
  final _newCharCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _allCharacters = List.of(widget.characters);
    final a = widget.initial;
    if (a != null) {
      for (final c in [a.character, ...a.others]) {
        if (!_allCharacters.contains(c)) _allCharacters.add(c);
      }
      _character = a.character;
      _others.addAll(a.others);
      _type = a.type;
      _scene = a.scene.isEmpty ? widget.defaultScene : a.scene;
      _prop = a.prop;
      _outfit = a.outfit;
      _crowd = a.crowd;
      _time = a.timeOfDay;
      _weather = a.weather;
      _camera = a.camera;
      _emotion = a.emotion;
      _effect = a.effect;
      _sound = a.sound;
      _focus = a.focus;
      _seconds = a.duration.clamp(2, 30);
      _textCtrl.text = a.text;
    } else {
      _character = _allCharacters.first;
      _scene = widget.defaultScene;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _newCharCtrl.dispose();
    super.dispose();
  }

  void _addCharacter(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    setState(() {
      if (!_allCharacters.contains(clean)) _allCharacters.add(clean);
      _character = clean;
      _others.remove(clean);
      _newCharCtrl.clear();
    });
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );

  Widget _chips(List<String> items, String selected, ValueChanged<String> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return ChoiceChip(
          label: Text(item.isEmpty ? 'الأساسية' : item),
          selected: selected == item,
          selectedColor: AppColors.primary,
          onSelected: (_) => setState(() => onPick(item)),
        );
      }).toList(),
    );
  }

  void _save() {
    Navigator.pop(
      context,
      StoryAction(
        id: widget.initial?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        character: _character,
        others: _others.toList(),
        crowd: _crowd,
        focus: _focus,
        type: _type,
        text: _textCtrl.text.trim(),
        duration: _seconds,
        scene: _scene,
        prop: _prop,
        outfit: _outfit,
        timeOfDay: _time,
        weather: _weather,
        camera: _camera,
        emotion: _emotion,
        effect: _effect,
        sound: _sound,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      maxChildSize: 0.95,
      builder: (context, scrollCtrl) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(editing ? 'تعديل الحركة' : 'حركة جديدة في الحلقة',
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            _title('الشخصية الأساسية'),
            _chips(_allCharacters, _character, (v) {
              _character = v;
              _others.remove(v);
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newCharCtrl,
                    decoration: InputDecoration(
                      hintText: 'شخصية جديدة، مثلا: الجارة أم أحمد',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _addCharacter(_newCharCtrl.text),
                  child: const Text('أضف'),
                ),
              ],
            ),
            _title('أو اختار من أدوار الحياة'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: Catalog.roles.map((role) {
                return ActionChip(
                  label: Text(role),
                  backgroundColor: AppColors.surfaceLight,
                  onPressed: () => _addCharacter(role),
                );
              }).toList(),
            ),
            _title('شخصيات معاها في المشهد'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allCharacters
                  .where((c) => c != _character)
                  .map((c) => FilterChip(
                        label: Text(c),
                        selected: _others.contains(c),
                        selectedColor: AppColors.gold,
                        onSelected: (on) => setState(
                            () => on ? _others.add(c) : _others.remove(c)),
                      ))
                  .toList(),
            ),
            _title('الكاميرا مركزة على منو؟'),
            _chips(['', _character, ..._others], _focus, (v) => _focus = v),
            _title('المشهد'),
            _chips(Catalog.scenes, _scene, (v) => _scene = v),
            _title('الحركة'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ActionType.values.map((t) {
                return ChoiceChip(
                  label: Text(t.label),
                  selected: _type == t,
                  selectedColor: AppColors.primary,
                  onSelected: (_) => setState(() => _type = t),
                );
              }).toList(),
            ),
            _title('زمن الحركة: ${_seconds.round()} ثانية'),
            Slider(
              value: _seconds,
              min: 2,
              max: 30,
              divisions: 28,
              activeColor: AppColors.gold,
              label: '${_seconds.round()} ثانية',
              onChanged: (v) => setState(() => _seconds = v),
            ),
            _title('كلام الشخصية'),
            TextField(
              controller: _textCtrl,
              decoration: InputDecoration(
                hintText: 'مثلا: ابنك عيان، تعال سريع',
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
            _title('الأداة أو العربية'),
            _chips(Catalog.props, _prop, (v) => _prop = v),
            _title('الملابس'),
            _chips(Catalog.outfits, _outfit, (v) => _outfit = v),
            _title('زحمة الخلفية'),
            _chips(Catalog.crowds, _crowd, (v) => _crowd = v),
            _title('زمن اليوم'),
            _chips(Catalog.times, _time, (v) => _time = v),
            _title('الجو'),
            _chips(Catalog.weathers, _weather, (v) => _weather = v),
            _title('الكاميرا'),
            _chips(Catalog.cameras, _camera, (v) => _camera = v),
            _title('تعبير الوش'),
            _chips(Catalog.emotions, _emotion, (v) => _emotion = v),
            _title('المؤثرات'),
            _chips(Catalog.effects, _effect, (v) => _effect = v),
            _title('الصوت'),
            _chips(Catalog.sounds, _sound, (v) => _sound = v),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(editing ? 'احفظ التعديل' : 'أضف الحركة للحلقة'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
