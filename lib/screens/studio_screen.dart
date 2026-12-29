import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/project.dart';
import '../models/story_action.dart';
import '../models/voice_profile.dart';
import '../services/export_service.dart';
import '../services/photo_service.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/action_editor.dart';
import '../widgets/character_puppet.dart';
import '../widgets/scene_canvas.dart';
import 'templates_screen.dart';
import 'voice_screen.dart';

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
  final _boundaryKey = GlobalKey();
  List<StoryAction> _actions = [];
  Map<String, VoiceProfile> _voices = {};
  int _index = 0;
  bool _playing = false;
  bool _exporting = false;
  String? _photoPath;

  String get _key => 'hikawati_actions_${widget.project.id}';
  String get _photoKey => 'hikawati_photo_${widget.project.id}';
  String get _voicesKey => 'hikawati_voices_${widget.project.id}';

  double get _totalSeconds =>
      _actions.fold(0, (sum, a) => sum + a.duration);

  String get _totalLabel {
    final m = _totalSeconds ~/ 60;
    final s = (_totalSeconds % 60).round();
    return m == 0 ? '$s ثانية' : '$m دقيقة و $s ثانية';
  }

  static const _propEmoji = <String, String>{
    'عربية': '🚗', 'باص': '🚌', 'قطر': '🚆', 'طيارة': '✈️',
    'هليكوبتر': '🚁', 'سفينة': '🚢', 'قارب': '⛵', 'دراجة': '🚲',
    'موتر': '🏍️', 'صاروخ': '🚀', 'حصان': '🐴', 'جمل': '🐪',
    'حمار': '🫏', 'كلب': '🐶', 'قطة': '🐱', 'طير': '🐦', 'بطة': '🦆',
    'فرخة': '🐔', 'خروف': '🐑', 'بقرة': '🐄', 'أسد': '🦁', 'فيل': '🐘',
    'زرافة': '🦒', 'قرد': '🐵', 'باب الحوش': '🚪', 'باب': '🚪',
    'شباك': '🪟', 'كرسي': '🪑', 'طاولة': '🪑', 'مكتب وكرسي': '💼',
    'سرير': '🛏️', 'كنبة': '🛋️', 'دولاب': '🚪', 'مراية': '🪞',
    'تلفزيون': '📺', 'كمبيوتر': '💻', 'لابتوب': '💻', 'تلفون': '📱',
    'شجرة': '🌳', 'نخلة': '🌴', 'ورد': '🌹', 'نار': '🔥', 'خيمة': '⛺',
    'جسر': '🌉', 'سلم': '🪜', 'إشارة مرور': '🚦', 'عمود نور': '💡',
    'كورة': '⚽', 'شنطة': '🎒', 'شنطة مدرسة': '🎒', 'مظلة': '☂️',
    'كتاب': '📖', 'قلم': '✏️', 'مفتاح': '🔑', 'سبورة': '🧑‍🏫',
    'فلوس': '💵', 'هدية': '🎁', 'كيكة': '🎂', 'شاي': '🍵', 'قهوة': '☕',
    'عصير': '🧃', 'خبز': '🍞', 'فطور': '🍳', 'غدا': '🍲', 'عشا': '🍽️',
    'فواكه': '🍎', 'خضار': '🥕', 'سمك': '🐟', 'لحمة': '🍖',
    'شمسية بحر': '🏖️', 'رجل تلج': '⛄', 'فانوس': '🏮', 'شمعة': '🕯️',
    'علم': '🚩', 'بالونات': '🎈', 'جيتار': '🎸', 'طبلة': '🥁',
    'بيانو': '🎹', 'ميكروفون': '🎤', 'كاميرا': '📷', 'منظار': '🔭',
    'سيف': '⚔️', 'درع': '🛡️', 'تاج': '👑', 'خريطة': '🗺️',
    'كنز': '💎', 'مصباح سحري': '🪔',
  };

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && _playing) _next();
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
    final voicesRaw = prefs.getString(_voicesKey);
    setState(() => _photoPath = prefs.getString(_photoKey));
    if (voicesRaw != null) {
      final map = Map<String, dynamic>.from(jsonDecode(voicesRaw) as Map);
      setState(() {
        _voices = map.map(
          (k, v) => MapEntry(
              k, VoiceProfile.fromJson(Map<String, dynamic>.from(v as Map))),
        );
      });
    }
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

  Future<void> _openVoices() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VoiceScreen(project: widget.project)),
    );
    _load();
  }

  Future<void> _openTemplates() async {
    final actions = await Navigator.push<List<StoryAction>>(
      context,
      MaterialPageRoute(builder: (_) => const TemplatesScreen()),
    );
    if (actions == null || actions.isEmpty || !mounted) return;
    if (_actions.isEmpty) {
      setState(() {
        _actions = actions;
        _index = 0;
      });
      await _save();
      _msg('اتضافت الحلقة. زمنها $_totalLabel');
      return;
    }
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('عندك حلقة شغالة'),
        content: const Text('أضيف القالب في نهاية حلقتك، ولا أستبدلها بيهو؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'append'),
            child: const Text('أضيف في النهاية'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'replace'),
            child: const Text('استبدل'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    setState(() {
      if (choice == 'replace') {
        _actions = actions;
        _index = 0;
      } else {
        _actions = [..._actions, ...actions];
      }
    });
    await _save();
    _msg('تمام. زمن الحلقة بقى $_totalLabel');
  }

  Future<Uint8List?> _capture() async {
    final context = _boundaryKey.currentContext;
    if (context == null) return null;
    final boundary = context.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _export() async {
    if (_actions.isEmpty) {
      _msg('أضف حركات أول');
      return;
    }
    setState(() {
      _exporting = true;
      _playing = false;
    });
    _voice.stop();
    _msg('بجهز الفيديو، استنى شوية');

    final frames = <Uint8List>[];
    for (var i = 0; i < _actions.length; i++) {
      setState(() => _index = i);
      final count = (_actions[i].duration * 2).round().clamp(4, 40);
      for (var f = 0; f < count; f++) {
        _anim.value = count == 1 ? 0 : f / (count - 1);
        await WidgetsBinding.instance.endOfFrame;
        final frame = await _capture();
        if (frame != null) frames.add(frame);
      }
    }
    _anim.reset();
    setState(() {
      _index = 0;
      _exporting = false;
    });

    final service = ExportService();
    final file = await service.makeGif(frames, widget.project.title);
    if (file == null) {
      _msg('التصدير وقع، جرب تاني');
      return;
    }
    await service.share(file, widget.project.title);
  }

  StoryAction? get _current =>
      _actions.isEmpty ? null : _actions[_index.clamp(0, _actions.length - 1)];

  void _speakCurrent() {
    final c = _current;
    if (c != null && c.text.isNotEmpty) {
      _voice.speak(
        c.character,
        c.text,
        profile: _voices[c.character] ?? const VoiceProfile(),
      );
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
      _msg('خلصت الحلقة');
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
    final action = await showModalBottomSheet<StoryAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ActionEditor(
        characters: widget.project.characters,
        defaultScene: _current?.scene.isNotEmpty == true
            ? _current!.scene
            : widget.project.scene,
      ),
    );
    if (action == null) return;
    setState(() => _actions.add(action));
    await _save();
    _msg('اتضافت. زمن الحلقة بقى $_totalLabel');
  }

  Widget _character(String character, ActionType action, double phase,
      {double scale = 1,
      bool photo = false,
      String outfit = 'عادية',
      String emotion = 'عادي'}) {
    return SizedBox(
      width: 110 * scale,
      height: 190 * scale,
      child: Stack(
        children: [
          CharacterPuppet(
            character: character,
            action: action,
            phase: phase,
            outfit: outfit,
            emotion: emotion,
          ),
          if (photo && _photoPath != null && File(_photoPath!).existsSync())
            Positioned(
              top: 16 * scale,
              left: 32 * scale,
              child: ClipOval(
                child: Image.file(
                  File(_photoPath!),
                  width: 46 * scale,
                  height: 46 * scale,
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
    final scene = current != null && current.scene.isNotEmpty
        ? current.scene
        : widget.project.scene;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.title),
        actions: [
          IconButton(
            onPressed: _openTemplates,
            icon: const Icon(Icons.library_books),
            tooltip: 'القوالب',
          ),
          IconButton(
            onPressed: _openVoices,
            icon: const Icon(Icons.record_voice_over),
            tooltip: 'الأصوات',
          ),
          IconButton(
            onPressed: _pickPhoto,
            icon: const Icon(Icons.add_a_photo),
            tooltip: 'صورتك',
          ),
          IconButton(
            onPressed: _exporting ? null : _export,
            icon: Icon(_exporting ? Icons.hourglass_top : Icons.share),
            tooltip: 'تصدير',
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
            child: RepaintBoundary(
              key: _boundaryKey,
              child: AnimatedBuilder(
                animation: _anim,
                builder: (context, _) {
                  final phase = _anim.value;
                  final action = current?.type ?? ActionType.stand;
                  final character =
                      current?.character ?? widget.project.characters.first;
                  final others = current?.others ?? const <String>[];
                  final width = MediaQuery.of(context).size.width;
                  var left = 0.38;
                  if (action == ActionType.walk ||
                      action == ActionType.run ||
                      action == ActionType.drive ||
                      action == ActionType.enter ||
                      action == ActionType.fly ||
                      action == ActionType.swim) {
                    left = 0.05 + phase * 0.45;
                  } else if (action == ActionType.exit) {
                    left = 0.45 + phase * 0.55;
                  }
                  final riding = action == ActionType.drive ||
                      action == ActionType.getIn ||
                      action == ActionType.fly;
                  final propEmoji =
                      current == null ? null : _propEmoji[current.prop];
                  final focusScale =
                      current?.camera == 'قريبة على الوش' ? 1.35 : 1.0;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      SceneCanvas(
                        scene: scene,
                        timeOfDay: current?.timeOfDay ?? 'نهار',
                        weather: current?.weather ?? 'صافي',
                        crowd: current?.crowd ?? 'بدون',
                        phase: phase,
                      ),
                      for (var i = 0; i < others.length; i++)
                        Positioned(
                          left: width * (0.06 + i * 0.17),
                          bottom: 8,
                          child: _character(others[i], ActionType.stand, phase,
                              scale: 0.85),
                        ),
                      if (propEmoji != null)
                        Positioned(
                          left: width * left - (riding ? 34 : -64),
                          bottom: riding ? 2 : 10,
                          child: Text(
                            propEmoji,
                            style: TextStyle(fontSize: riding ? 104 : 58),
                          ),
                        ),
                      Positioned(
                        left: width * left,
                        bottom: riding ? 62 : 8,
                        child: _character(
                          character,
                          action,
                          phase,
                          scale: riding ? 0.72 : focusScale,
                          photo: true,
                          outfit: current?.outfit ?? 'عادية',
                          emotion: current?.emotion ?? 'عادي',
                        ),
                      ),
                      if (current != null && current.effect != 'بدون')
                        Positioned(
                          top: 54,
                          left: width * left,
                          child: Text(
                            {
                                  'قلوب': '💖💖💖',
                                  'نجوم': '⭐✨⭐',
                                  'نار': '🔥🔥',
                                  'دخان': '💨💨',
                                  'انفجار': '💥',
                                  'برق': '⚡⚡',
                                  'فقاعات': '🫧🫧🫧',
                                  'ورق ملون': '🎉🎊',
                                  'فراشات': '🦋🦋',
                                  'غبار': '🌫️',
                                  'مطر قلوب': '💖💗💖',
                                  'ألعاب نارية': '🎆🎇',
                                  'سحر': '✨🪄✨',
                                }[current.effect] ??
                                '✨',
                            style: const TextStyle(fontSize: 30),
                          ),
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
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                    onPressed: _restart, icon: const Icon(Icons.replay)),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _exporting ? null : _playPause,
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  label: Text(_playing ? 'إيقاف' : 'شغل الحلقة'),
                ),
                const SizedBox(width: 12),
                Chip(
                  backgroundColor: AppColors.surfaceLight,
                  label: Text('الزمن: $_totalLabel'),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: _actions.isEmpty
                ? const Center(
                    child: Text(
                      'الحلقة فاضية.\nاضغط + وابني من الصفر،\nأو اضغط علامة الكتب فوق واختار قالب.',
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
                          title: Text(
                              '${a.character}: ${a.type.label} (${a.duration.round()} ث)'),
                          subtitle: Text([
                            if (a.scene.isNotEmpty) a.scene,
                            if (a.others.isNotEmpty)
                              'معاهو ${a.others.join('، ')}',
                            if (a.text.isNotEmpty) a.text,
                          ].join(' • ')),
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
